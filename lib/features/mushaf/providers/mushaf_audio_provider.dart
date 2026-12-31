import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:thekr_app/core/services/app_audio.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_audio_downloads.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_media_session.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_reciter.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_highlight_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// How to play: which verses, how many times, how fast, by whom.
@immutable
class MushafPlayPlan {
  /// First and last verse (unique numbers, inclusive).
  final int fromUq;
  final int toUq;

  /// Times each verse is recited before moving on (1 = once).
  final int ayahRepeat;

  /// Times the whole range is played (0 = without end).
  final int rangeRepeat;

  /// After the range, goes on surah by surah to the end of the Quran (the
  /// range is one surah at a time, so the player never holds thousands of
  /// verses).
  final bool onward;

  const MushafPlayPlan({
    required this.fromUq,
    required this.toUq,
    this.ayahRepeat = 1,
    this.rangeRepeat = 1,
    this.onward = false,
  });

  MushafPlayPlan copyWith({
    int? fromUq,
    int? toUq,
    int? ayahRepeat,
    int? rangeRepeat,
    bool? onward,
  }) => MushafPlayPlan(
    fromUq: fromUq ?? this.fromUq,
    toUq: toUq ?? this.toUq,
    ayahRepeat: ayahRepeat ?? this.ayahRepeat,
    rangeRepeat: rangeRepeat ?? this.rangeRepeat,
    onward: onward ?? this.onward,
  );

  int get length => toUq - fromUq + 1;
}

/// Playback speeds offered everywhere (panel, player, mini player).
const kMushafSpeeds = [0.75, 1.0, 1.25, 1.5, 2.0];

@immutable
class MushafAudioState {
  final MushafReciter reciter;
  final double speed;

  /// The plan being played, or null when idle.
  final MushafPlayPlan? plan;

  /// Verse being recited.
  final int? currentUq;

  /// 1-based pass over the verse / the range, for the "2/3" counters.
  final int ayahPass;
  final int rangePass;

  final bool playing;
  final bool loading;

  /// Set when the recording could not be loaded (no connection...).
  final String? error;

  const MushafAudioState({
    required this.reciter,
    this.speed = 1,
    this.plan,
    this.currentUq,
    this.ayahPass = 1,
    this.rangePass = 1,
    this.playing = false,
    this.loading = false,
    this.error,
  });

  bool get active => plan != null;

  MushafAudioState copyWith({
    MushafReciter? reciter,
    double? speed,
    MushafPlayPlan? Function()? plan,
    int? Function()? currentUq,
    int? ayahPass,
    int? rangePass,
    bool? playing,
    bool? loading,
    String? Function()? error,
  }) => MushafAudioState(
    reciter: reciter ?? this.reciter,
    speed: speed ?? this.speed,
    plan: plan == null ? this.plan : plan(),
    currentUq: currentUq == null ? this.currentUq : currentUq(),
    ayahPass: ayahPass ?? this.ayahPass,
    rangePass: rangePass ?? this.rangePass,
    playing: playing ?? this.playing,
    loading: loading ?? this.loading,
    error: error == null ? this.error : error(),
  );
}

/// Verse-by-verse recitation with ranges and repeats.
///
/// The plan is expanded into a playlist (each verse [ayahRepeat] times), so
/// playback is gapless and the player preloads the next verse. The range
/// repeat restarts the playlist when it ends. The verse being recited is
/// highlighted on its own layer and the reader follows it page by page.
class MushafAudioNotifier extends StateNotifier<MushafAudioState> {
  MushafAudioNotifier(this._ref)
    : super(MushafAudioState(reciter: MushafReciter.byId(_readReciter()))) {
    _subs.addAll([
      _player.currentIndexStream.listen(_onIndex),
      _player.playerStateStream.listen(_onPlayerState),
      // The notification's seek bar: the verse's length once known, and
      // the place after a seek.
      _player.durationStream.listen((_) => _publish()),
      _player.positionDiscontinuityStream.listen((_) => _publish()),
    ]);
    // One sound at a time: the radio starting stops the recitation, and a
    // short sound (a word, a sample) pauses it for a moment.
    AppAudio.register(
      AppAudioSource(
        id: appAudioId,
        isPlaying: () => state.active && _player.playing,
        stop: stop,
        pause: _player.pause,
        resume: () async {
          if (state.active) unawaited(_player.play());
        },
      ),
    );
    final speed = CacheHelper.getData(key: _speedKey);
    if (speed is double) state = state.copyWith(speed: speed);
  }

  /// The recitation's name among the app's players ([AppAudio]).
  static const appAudioId = 'quran';

  final Ref _ref;
  final AudioPlayer _player = AudioPlayer();
  final List<StreamSubscription<dynamic>> _subs = [];

  /// Verse of each playlist item.
  List<int> _items = const [];

  static const _reciterKey = 'mushaf.reciter';
  static const _speedKey = 'mushaf.speed';

  static String? _readReciter() {
    final id = CacheHelper.getData(key: _reciterKey);
    return id is String ? id : null;
  }

  // -------------------------------------------------------------- control

  /// Plays [plan]; [startUq] starts inside the range (the whole range stays
  /// the plan, for its repeats and the player's verse slider).
  Future<void> play(MushafPlayPlan plan, {int? startUq}) async {
    final from = plan.fromUq < plan.toUq ? plan.fromUq : plan.toUq;
    final to = plan.fromUq < plan.toUq ? plan.toUq : plan.fromUq;
    final fixed = plan.copyWith(fromUq: from, toUq: to);

    final items = <int>[];
    final sources = <AudioSource>[];
    for (var uq = from; uq <= to; uq++) {
      final ayah = MushafEngine.ayah(uq);
      if (ayah == null) continue;
      for (var i = 0; i < fixed.ayahRepeat; i++) {
        items.add(uq);
        sources.add(_sourceOf(ayah.surah, ayah.number));
      }
    }
    if (sources.isEmpty) return;
    // Whatever else plays (the radio) stops first.
    await AppAudio.claim(appAudioId);
    _items = items;
    final startIndex = startUq == null
        ? 0
        : items.indexOf(startUq).clamp(0, items.length - 1);

    state = state.copyWith(
      plan: () => fixed,
      currentUq: () => items[startIndex],
      ayahPass: 1,
      rangePass: 1,
      loading: true,
      error: () => null,
    );
    _ref.read(mushafHighlightProvider.notifier).setPlaying(items[startIndex]);

    // The notification and lock screen now show and control this recitation.
    MushafMediaSession.take(
      onPlay: _player.play,
      onPause: _player.pause,
      onStop: stop,
      onNext: next,
      onPrevious: previous,
      onSeek: seek,
    );
    _publish();

    try {
      await _player.setSpeed(state.speed);
      await _player.setAudioSources(sources, initialIndex: startIndex);
      unawaited(_player.play());
    } catch (e) {
      debugPrint('MushafAudio.play failed: $e');
      state = state.copyWith(
        loading: false,
        playing: false,
        error: () => AppLanguage.l10n.qCouldNotPlayTheRecitation,
      );
    }
  }

  /// Plays a single verse once (quick play from the verse sheet).
  Future<void> playAyah(int uq) => play(MushafPlayPlan(fromUq: uq, toUq: uq));

  /// Plays from [uq] to the end of its surah; with [onward], on to the end
  /// of the Quran.
  Future<void> playFrom(int uq, {bool onward = false}) =>
      play(MushafPlayPlan(fromUq: uq, toUq: _endOfSurah(uq), onward: onward));

  static int _endOfSurah(int uq) {
    final ayah = MushafEngine.ayah(uq);
    final surah = ayah == null ? null : MushafEngine.surah(ayah.surah);
    return surah == null
        ? uq
        : MushafEngine.ayahOf(surah.number, surah.ayahCount)?.uq ?? uq;
  }

  Future<void> togglePause() async {
    if (!state.active) return;
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> stop() async {
    await _player.stop();
    _items = const [];
    state = state.copyWith(
      plan: () => null,
      currentUq: () => null,
      playing: false,
      loading: false,
    );
    _ref.read(mushafHighlightProvider.notifier).setPlaying(null);
    MushafMediaSession.release();
  }

  /// Shows the verse being recited in the notification and lock screen.
  void _publish() {
    final uq = state.currentUq;
    final plan = state.plan;
    if (uq == null || plan == null) return;
    final ayah = MushafEngine.ayah(uq);
    if (ayah == null) return;
    final surah = MushafEngine.surah(ayah.surah)?.displayName ?? '';
    MushafMediaSession.update(
      id: 'mushaf-$uq',
      title: AppLanguage.l10n.surahAyah(surah, AppDigits.of(ayah.number)),
      subtitle: state.reciter.displayName,
      playing: state.playing,
      loading: state.loading,
      position: _player.position,
      duration: _player.duration,
      speed: state.speed,
      // «استمرار» goes on into the next surah.
      hasNext: uq < plan.toUq || _goesOn(plan),
      hasPrevious: uq > plan.fromUq,
    );
  }

  /// The plan carries on past its range, surah by surah.
  static bool _goesOn(MushafPlayPlan plan) =>
      plan.onward && plan.toUq < MushafEngine.ayahCount;

  /// «استمرار»: the next surah, the same way.
  Future<void> _nextSurah(MushafPlayPlan plan) {
    final next = plan.toUq + 1;
    return play(plan.copyWith(fromUq: next, toUq: _endOfSurah(next)));
  }

  /// Jumps to the next / previous verse of the plan (skipping repeats).
  Future<void> next() => _skipVerse(1);
  Future<void> previous() => _skipVerse(-1);

  Future<void> _skipVerse(int direction) async {
    final index = _player.currentIndex;
    if (index == null || _items.isEmpty) return;
    final current = _items[index];
    var i = index;
    while (i >= 0 && i < _items.length && _items[i] == current) {
      i += direction;
    }
    if (direction < 0 && i >= 0) {
      // Go to the first repeat of the previous verse.
      final prev = _items[i];
      while (i > 0 && _items[i - 1] == prev) {
        i--;
      }
    }
    if (i >= _items.length) {
      final plan = state.plan;
      if (direction > 0 && plan != null && _goesOn(plan)) {
        await _nextSurah(plan);
      }
      return;
    }
    if (i < 0) return;
    await _player.seek(Duration.zero, index: i);
  }

  Future<void> setSpeed(double speed) async {
    state = state.copyWith(speed: speed);
    CacheHelper.saveData(key: _speedKey, value: speed);
    await _player.setSpeed(speed);
    _publish();
  }

  /// The recording of a verse: the downloaded file when there is one (works
  /// offline), otherwise streamed.
  AudioSource _sourceOf(int surah, int ayah) {
    final file = MushafAudioDownloads.fileOf(state.reciter, surah, ayah);
    if (file != null) return AudioSource.file(file);
    return AudioSource.uri(Uri.parse(state.reciter.urlOf(surah, ayah)));
  }

  /// Position in the verse being recited, and its length (for the player).
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;

  /// Moves to [position] in the verse being recited.
  Future<void> seek(Duration position) => _player.seek(position);

  /// Goes to a verse of the running range (its first repeat).
  Future<void> jumpTo(int uq) async {
    final index = _items.indexOf(uq);
    if (index < 0) return;
    await _player.seek(Duration.zero, index: index);
    if (!_player.playing) unawaited(_player.play());
  }

  /// Goes to any verse while playing: one inside the running passage is
  /// jumped to; one outside starts a new passage from it to the end of its
  /// surah, keeping reciter, speed and repeats.
  Future<void> goTo(int uq) async {
    final plan = state.plan;
    if (plan == null) return;
    if (uq >= plan.fromUq && uq <= plan.toUq) return jumpTo(uq);
    final ayah = MushafEngine.ayah(uq);
    final surah = ayah == null ? null : MushafEngine.surah(ayah.surah);
    final end = surah == null
        ? uq
        : MushafEngine.ayahOf(surah.number, surah.ayahCount)?.uq ?? uq;
    await play(plan.copyWith(fromUq: uq, toUq: end));
  }

  /// Changes the repeats while playing. The range repeat applies at once;
  /// a new verse repeat rebuilds the playlist from the current verse.
  Future<void> setRepeats({int? ayahRepeat, int? rangeRepeat}) async {
    final plan = state.plan;
    if (plan == null) return;
    final next = plan.copyWith(
      ayahRepeat: ayahRepeat,
      rangeRepeat: rangeRepeat,
    );
    if (ayahRepeat == null || ayahRepeat == plan.ayahRepeat) {
      state = state.copyWith(plan: () => next);
      return;
    }
    final pass = state.rangePass;
    await play(next, startUq: state.currentUq);
    state = state.copyWith(rangePass: pass);
  }

  /// Changes the reciter; a running plan restarts from the current verse.
  Future<void> setReciter(MushafReciter reciter) async {
    state = state.copyWith(reciter: reciter);
    CacheHelper.saveData(key: _reciterKey, value: reciter.id);
    final plan = state.plan;
    final current = state.currentUq;
    if (plan != null && current != null) {
      await play(plan, startUq: current);
    }
  }

  // -------------------------------------------------------------- events

  void _onIndex(int? index) {
    if (index == null || index >= _items.length) return;
    final uq = _items[index];
    var pass = 1;
    for (var i = index - 1; i >= 0 && _items[i] == uq; i--) {
      pass++;
    }
    final changed = uq != state.currentUq;
    state = state.copyWith(currentUq: () => uq, ayahPass: pass);
    if (!changed) return;
    _publish();
    _ref.read(mushafHighlightProvider.notifier).setPlaying(uq);
    // The reader follows the recitation onto the next page.
    final ayah = MushafEngine.ayah(uq);
    if (ayah != null && ayah.page != _ref.read(mushafReaderProvider).page) {
      _ref.read(mushafJumpProvider.notifier).state = MushafJumpRequest(
        ayah.page,
        animate: true,
      );
    }
  }

  void _onPlayerState(PlayerState s) {
    final loading =
        s.processingState == ProcessingState.loading ||
        s.processingState == ProcessingState.buffering;
    final changed = s.playing != state.playing || loading != state.loading;
    state = state.copyWith(playing: s.playing, loading: loading);
    if (changed && state.active) _publish();

    if (s.processingState == ProcessingState.completed && state.active) {
      final plan = state.plan!;
      final more = plan.rangeRepeat == 0 || state.rangePass < plan.rangeRepeat;
      if (more) {
        state = state.copyWith(rangePass: state.rangePass + 1);
        _player.seek(Duration.zero, index: 0).then((_) => _player.play());
      } else if (_goesOn(plan)) {
        _nextSurah(plan);
      } else {
        stop();
      }
    }
  }

  @override
  void dispose() {
    AppAudio.unregister(appAudioId);
    MushafMediaSession.release();
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}

/// Kept alive app-wide, so a recitation goes on after leaving the reader
/// (controlled from the notification).
final mushafAudioProvider =
    StateNotifierProvider<MushafAudioNotifier, MushafAudioState>(
      (ref) => MushafAudioNotifier(ref),
    );
