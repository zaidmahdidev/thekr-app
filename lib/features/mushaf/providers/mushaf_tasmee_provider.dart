import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tasmee_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_tasmee_models.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_audio_provider.dart';

/// Recitation testing as the page sees it: whether it is on, which page is
/// tested, and a revision that changes with every word the engine marks
/// (lines of that page rebuild on it).
@immutable
class MushafTasmeeState {
  final bool active;
  final int page;
  final int revision;

  const MushafTasmeeState({
    this.active = false,
    this.page = -1,
    this.revision = 0,
  });
}

class MushafTasmeeNotifier extends StateNotifier<MushafTasmeeState> {
  MushafTasmeeNotifier() : super(const MushafTasmeeState()) {
    _unlisten = MushafTasmeeEngine.listen(_sync);
  }

  late final VoidCallback _unlisten;

  void _sync() {
    if (!mounted) return;
    state = MushafTasmeeState(
      active: MushafTasmeeEngine.isActive,
      page: MushafTasmeeEngine.page,
      revision: state.revision + 1,
    );
  }

  Future<void> start(int page) async {
    await MushafTasmeeEngine.enter(page);
    _sync();
  }

  void stop() {
    MushafTasmeeEngine.exit();
    _sync();
  }

  /// The page on screen changed: the engine moves its test to it.
  void setPage(int page) {
    if (!state.active) return;
    MushafTasmeeEngine.setPage(page);
  }

  @override
  void dispose() {
    _unlisten();
    super.dispose();
  }
}

/// The hidden font of a page is ready (loaded on first read): the page
/// hides its unsaid words only once it is, and shows them until then.
final mushafHiddenFontProvider = FutureProvider.family<bool, int>(
  (ref, page) => MushafTasmeeEngine.hiddenFontReadyFor(page)
      ? Future.value(true)
      : MushafTasmeeEngine.loadHiddenFont(page),
);

final mushafTasmeeProvider =
    StateNotifierProvider<MushafTasmeeNotifier, MushafTasmeeState>(
      (ref) => MushafTasmeeNotifier(),
    );

// ------------------------------------------------------------- the bar

/// Recitation testing as the bar and its sheets see it: the engine's
/// status, teacher mode's progress, and a signal to show the result.
@immutable
class MushafTasmeeSessionState {
  final MushafTasmeeStatus status;
  final MushafTeacherPhase teacherPhase;

  /// Verse being taught (0-based) and the verses of the page.
  final int teacherIndex;
  final int teacherTotal;

  /// The last attempt at the verse was not good enough: say it again.
  final bool teacherRetrying;

  /// Changes each time a finished test should show its result (once per
  /// session).
  final int resultRequest;

  const MushafTasmeeSessionState({
    this.status = const MushafTasmeeStatus(),
    this.teacherPhase = MushafTeacherPhase.idle,
    this.teacherIndex = 0,
    this.teacherTotal = 0,
    this.teacherRetrying = false,
    this.resultRequest = 0,
  });

  /// Teacher mode is running its verse-by-verse loop.
  bool get teaching =>
      teacherPhase == MushafTeacherPhase.qariPlaying ||
      teacherPhase == MushafTeacherPhase.userRecording ||
      teacherPhase == MushafTeacherPhase.evaluating;

  MushafTasmeeSessionState copyWith({
    MushafTasmeeStatus? status,
    MushafTeacherPhase? teacherPhase,
    int? teacherIndex,
    int? teacherTotal,
    bool? teacherRetrying,
    int? resultRequest,
  }) => MushafTasmeeSessionState(
    status: status ?? this.status,
    teacherPhase: teacherPhase ?? this.teacherPhase,
    teacherIndex: teacherIndex ?? this.teacherIndex,
    teacherTotal: teacherTotal ?? this.teacherTotal,
    teacherRetrying: teacherRetrying ?? this.teacherRetrying,
    resultRequest: resultRequest ?? this.resultRequest,
  );
}

/// Drives the tasmee bar: mirrors the engine, runs teacher mode (the
/// reciter reads a verse, then the reader repeats it until it is right),
/// and decides when the result is shown.
class MushafTasmeeSessionNotifier
    extends StateNotifier<MushafTasmeeSessionState> {
  MushafTasmeeSessionNotifier(this._ref)
    : super(MushafTasmeeSessionState(status: MushafTasmeeEngine.status())) {
    _unlisten = MushafTasmeeEngine.listenControls(_scheduleSync);
  }

  final Ref _ref;
  late final VoidCallback _unlisten;
  bool _syncQueued = false;

  /// The result of this session was already shown (reset when recording
  /// starts again), as the library's own bar does.
  bool _resultShown = false;

  /// Bumped to cancel a running teacher loop.
  int _teacherGen = 0;

  /// Mistakes of each taught verse (its last, passing attempt).
  final Map<int, List<MushafTasmeeMistake>> _teacherMistakes = {};

  /// Marks of the other verses while one verse is being tested.
  MushafTasmeeMarks? _heldMarks;
  int _heldUq = -1;

  static const _tick = Duration(milliseconds: 150);

  // ------------------------------------------------------------- sync

  /// The engine fires several changes per event: one rebuild for them all.
  void _scheduleSync() {
    if (_syncQueued) return;
    _syncQueued = true;
    scheduleMicrotask(() {
      _syncQueued = false;
      _sync();
    });
  }

  void _sync() {
    if (!mounted) return;
    final status = MushafTasmeeEngine.status();
    var request = state.resultRequest;
    if (status.session == MushafTasmeeSession.recording) _resultShown = false;
    if (status.session == MushafTasmeeSession.finished &&
        !_resultShown &&
        status.mode != MushafTasmeeMode.teacher) {
      _resultShown = true;
      request++;
    }
    state = state.copyWith(status: status, resultRequest: request);
  }

  // ---------------------------------------------------------- actions

  /// The big round button: download the model, start, or stop.
  Future<void> toggle() async {
    final status = state.status;
    if (status.needsModel) {
      if (!status.downloadingModel) await MushafTasmeeEngine.downloadModel();
      return;
    }
    if (status.mode == MushafTasmeeMode.teacher) {
      if (state.teacherPhase == MushafTeacherPhase.userRecording &&
          status.engine == MushafTasmeeEngineKind.online &&
          status.session == MushafTasmeeSession.recording) {
        // The server judges after the reader stops: this ends the attempt
        // and the lesson goes on.
        await MushafTasmeeEngine.stopRecording();
      } else if (state.teaching) {
        await stopTeacher();
      } else {
        unawaited(_runTeacher());
      }
      return;
    }
    switch (status.session) {
      case MushafTasmeeSession.recording:
      case MushafTasmeeSession.paused:
        // A word waiting for correction is left as it was said.
        if (status.correction != null) {
          await MushafTasmeeEngine.resolveWord(accepted: false);
        }
        await MushafTasmeeEngine.stopRecording();
      case MushafTasmeeSession.preparing:
      case MushafTasmeeSession.processing:
        return;
      case MushafTasmeeSession.idle:
        await MushafTasmeeEngine.startRecording();
      case MushafTasmeeSession.finished:
      case MushafTasmeeSession.error:
        // A new test hides the words again and forgets the last marks.
        await MushafTasmeeEngine.retry();
        await MushafTasmeeEngine.startRecording();
    }
  }

  /// Starts the page again from the beginning.
  Future<void> retry() async {
    await stopTeacher(reset: true);
    await MushafTasmeeEngine.retry();
    _sync();
  }

  Future<void> setMode(MushafTasmeeMode mode) async {
    if (mode == state.status.mode) return;
    await stopTeacher(reset: true);
    await MushafTasmeeEngine.setMode(mode);
    _sync();
  }

  void toggleWords() => MushafTasmeeEngine.toggleShowAllWords();

  Future<void> downloadModel() => MushafTasmeeEngine.downloadModel();

  Future<void> deleteModel() async {
    await MushafTasmeeEngine.deleteModel();
    _sync();
  }

  void setEngine(MushafTasmeeEngineKind kind) =>
      MushafTasmeeEngine.setEngine(kind);

  void setServerUrl(String url) => MushafTasmeeEngine.setServerUrl(url);

  Future<bool> testServer() => MushafTasmeeEngine.testServer();

  Future<void> retryWord() => MushafTasmeeEngine.retryWord();

  Future<void> acceptWord() => MushafTasmeeEngine.resolveWord(accepted: true);

  Future<void> skipWord() => MushafTasmeeEngine.resolveWord(accepted: false);

  /// The result of the test on the page.
  MushafTasmeeResult result() {
    if (state.teacherPhase == MushafTeacherPhase.pageDone) {
      final keys = _teacherMistakes.keys.toList()..sort();
      return MushafTasmeeEngine.result(
        mistakes: [for (final k in keys) ..._teacherMistakes[k]!],
      );
    }
    return MushafTasmeeEngine.result();
  }

  // ---------------------------------------------------------- teacher

  void _setTeacher(
    MushafTeacherPhase phase, {
    int? index,
    int? total,
    bool? retrying,
  }) {
    if (!mounted) return;
    state = state.copyWith(
      teacherPhase: phase,
      teacherIndex: index,
      teacherTotal: total,
      teacherRetrying: retrying,
    );
  }

  Future<void> _runTeacher() async {
    final gen = ++_teacherGen;
    bool alive() =>
        mounted && gen == _teacherGen && MushafTasmeeEngine.isActive;

    // A finished page starts over.
    if (state.teacherPhase == MushafTeacherPhase.pageDone) {
      _teacherMistakes.clear();
      await MushafTasmeeEngine.retry();
      if (!alive()) return;
      _setTeacher(MushafTeacherPhase.idle, index: 0, retrying: false);
    }

    final total = MushafTasmeeEngine.verseCount;
    if (total == 0) return;
    var index = state.teacherIndex.clamp(0, total - 1);
    var retrying = state.teacherRetrying;

    while (index < total) {
      final uq = MushafTasmeeEngine.verseUq(index);
      if (uq < 0) break;

      // The reciter reads the verse.
      _setTeacher(
        MushafTeacherPhase.qariPlaying,
        index: index,
        total: total,
        retrying: retrying,
      );
      await _playQari(uq, alive);
      if (!alive()) return;
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!alive()) return;

      // The reader repeats it.
      _setTeacher(MushafTeacherPhase.userRecording);
      _heldMarks = MushafTasmeeEngine.marks();
      _heldUq = uq;
      await MushafTasmeeEngine.startVerseRecording(index);
      while (alive() && MushafTasmeeEngine.sessionRunning) {
        await Future<void>.delayed(_tick);
      }
      if (!alive()) return;

      _setTeacher(MushafTeacherPhase.evaluating);
      await MushafTasmeeEngine.settleAttempt();
      _restoreHeldMarks();
      if (!alive()) return;

      final status = MushafTasmeeEngine.status();
      if (!status.hasResult) {
        // The attempt could not even start (microphone, model, server):
        // the bar shows why; the reader resumes from this verse.
        _setTeacher(MushafTeacherPhase.idle, retrying: false);
        return;
      }
      if (MushafTasmeeEngine.lastAttemptPassed) {
        _teacherMistakes[index] = MushafTasmeeEngine.lastMistakes();
        index++;
        retrying = false;
      } else {
        retrying = true;
      }
    }

    if (!alive()) return;
    _setTeacher(
      MushafTeacherPhase.pageDone,
      index: total,
      total: total,
      retrying: false,
    );
    state = state.copyWith(resultRequest: state.resultRequest + 1);
  }

  /// Plays the verse with the reader's reciter and waits for it to end
  /// (or to be stopped from the player).
  Future<void> _playQari(int uq, bool Function() alive) async {
    final audio = _ref.read(mushafAudioProvider.notifier);
    await audio.playAyah(uq);
    while (alive()) {
      final a = _ref.read(mushafAudioProvider);
      if (!a.active) return;
      if (a.error != null) {
        // No recording (offline...): the reader recites without it.
        await audio.stop();
        return;
      }
      await Future<void>.delayed(_tick);
    }
  }

  void _restoreHeldMarks() {
    final marks = _heldMarks;
    if (marks != null) {
      MushafTasmeeEngine.restoreMarks(marks, exceptUq: _heldUq);
    }
    _heldMarks = null;
    _heldUq = -1;
  }

  /// Stops teacher mode (the reciter and the microphone). The next start
  /// goes on from the same verse unless [reset].
  Future<void> stopTeacher({bool reset = false}) async {
    final phase = state.teacherPhase;
    _teacherGen++;
    if (phase == MushafTeacherPhase.qariPlaying) {
      await _ref.read(mushafAudioProvider.notifier).stop();
    }
    if (MushafTasmeeEngine.sessionRunning) {
      await MushafTasmeeEngine.stopRecording();
    }
    _restoreHeldMarks();
    if (reset) _teacherMistakes.clear();
    _setTeacher(
      MushafTeacherPhase.idle,
      index: reset || phase == MushafTeacherPhase.pageDone
          ? 0
          : state.teacherIndex,
      retrying: false,
    );
  }

  // ----------------------------------------------------------- events

  void _onPageChanged() {
    if (!mounted) return;
    if (state.teaching || state.teacherPhase != MushafTeacherPhase.idle) {
      unawaited(stopTeacher(reset: true));
    }
    MushafTasmeeEngine.clearResult();
    _sync();
  }

  void _onExit() {
    if (!mounted) return;
    if (state.teacherPhase != MushafTeacherPhase.idle) {
      unawaited(stopTeacher(reset: true));
    }
    _resultShown = false;
    _sync();
  }

  @override
  void dispose() {
    _teacherGen++;
    _unlisten();
    super.dispose();
  }
}

final mushafTasmeeSessionProvider =
    StateNotifierProvider<
      MushafTasmeeSessionNotifier,
      MushafTasmeeSessionState
    >((ref) {
      final notifier = MushafTasmeeSessionNotifier(ref);
      ref.listen<int>(mushafTasmeeProvider.select((s) => s.page), (
        previous,
        next,
      ) {
        if (previous != null && previous > 0 && next > 0 && previous != next) {
          notifier._onPageChanged();
        }
      });
      ref.listen<bool>(mushafTasmeeProvider.select((s) => s.active), (_, on) {
        if (!on) notifier._onExit();
      });
      return notifier;
    });
