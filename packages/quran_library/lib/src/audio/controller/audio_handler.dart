part of '../audio.dart';

/// A player of the host app that takes over the system media session
/// (notification, lock screen, headset buttons) while it plays.
///
/// Only one audio_service may exist per app and this package owns it, so a
/// host app with its own player plugs in here instead of starting another.
class ExternalMediaSession {
  const ExternalMediaSession({
    required this.onPlay,
    required this.onPause,
    required this.onStop,
    this.onNext,
    this.onPrevious,
    this.onSeek,
  });

  final Future<void> Function() onPlay;
  final Future<void> Function() onPause;
  final Future<void> Function() onStop;
  final Future<void> Function()? onNext;
  final Future<void> Function()? onPrevious;
  final Future<void> Function(Duration position)? onSeek;
}

/// Lets the host app drive the media session (see [ExternalMediaSession]).
class QuranMediaSession {
  QuranMediaSession._();

  /// Whether the system session is ready (audio_service initialised).
  static bool get isAvailable {
    try {
      return AudioCtrl.instance.state.audioServiceInitialized.value;
    } catch (_) {
      return false;
    }
  }

  /// The host player takes the session; the package's own player events are
  /// ignored until [release].
  static void take(ExternalMediaSession session) =>
      AudioHandler.instance._external = session;

  /// Shows what the host player is playing and its state.
  static void update({
    required MediaItem item,
    required bool playing,
    required bool loading,
    required Duration position,
    bool hasNext = true,
    bool hasPrevious = true,
  }) {
    final h = AudioHandler.instance;
    if (h._external == null) return;
    h.mediaItem.add(item);
    final controls = [
      if (hasPrevious) MediaControl.skipToPrevious,
      playing ? MediaControl.pause : MediaControl.play,
      if (hasNext) MediaControl.skipToNext,
      MediaControl.stop,
    ];
    h.playbackState.add(
      PlaybackState(
        controls: controls,
        // The compact notification shows previous / play-pause / next.
        androidCompactActionIndices: [
          for (var i = 0; i < controls.length; i++)
            if (controls[i] != MediaControl.stop) i,
        ],
        processingState: loading
            ? AudioProcessingState.buffering
            : AudioProcessingState.ready,
        playing: playing,
        updatePosition: position,
      ),
    );
  }

  /// The host player is done: the session goes idle and back to the package.
  static void release() {
    final h = AudioHandler.instance;
    if (h._external == null) return;
    h._external = null;
    h.playbackState.add(
      PlaybackState(processingState: AudioProcessingState.idle),
    );
  }
}

class AudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  static final AudioHandler _instance = AudioHandler._internal();
  static AudioHandler get instance => _instance;

  final surahCtrl = AudioCtrl.instance;

  /// Host player holding the session, if any (see [QuranMediaSession]).
  ExternalMediaSession? _external;

  // final audioHandler = AudioService();

  AudioHandler._internal() {
    // الاستماع لتغيرات حالة التشغيل
    // Listened rather than piped, so a host player can publish its own state
    // while it holds the session.
    surahCtrl.state.audioPlayer.playbackEventStream.listen(
      (event) {
        if (_external == null) playbackState.add(_transformEvent(event));
      },
      onError: (Object _) {},
    );

    // إضافة العنصر الصوتي الأولي
    mediaItem.add(surahCtrl.mediaItem);

    // تحديث mediaItem عند تغيير السورة من داخل اللاعب
    // surahCtrl.state.audioPlayer.currentIndexStream.listen((index) {
    //   if (index != null && index >= 0 && index < 114) {
    //     surahCtrl.state.surahNum.value = index + 1;
    //     final newMediaItem = surahCtrl.mediaItem;
    //     mediaItem.add(newMediaItem);
    //   }
    // });
  }

  @override
  Future<void> play() async {
    if (_external != null) return _external!.onPlay();
    log('Surah is playing');
    surahCtrl.state.isPlaying.value = true;
    await surahCtrl.state.audioPlayer.play();
  }

  @override
  Future<void> pause() async {
    if (_external != null) return _external!.onPause();
    log('Surah is paused');
    surahCtrl.state.isPlaying.value = false;
    await surahCtrl.state.audioPlayer.pause();
  }

  @override
  Future<void> skipToNext() async {
    if (_external != null) return _external!.onNext?.call();
    if (surahCtrl.state.currentAudioListSurahNum.value < 114) {
      await surahCtrl.playNextSurah();
    }
  }

  @override
  Future<void> skipToPrevious() async {
    if (_external != null) return _external!.onPrevious?.call();
    if (surahCtrl.state.currentAudioListSurahNum.value > 1) {
      await surahCtrl.playPreviousSurah();
    }
  }

  @override
  Future<void> seek(Duration position) async {
    if (_external != null) return _external!.onSeek?.call(position);
    return surahCtrl.state.audioPlayer.seek(position);
  }

  @override
  Future<void> stop() async {
    if (_external != null) return _external!.onStop();
    await surahCtrl.state.audioPlayer.stop();
  }

  /// تحويل حدث just_audio إلى حالة audio_service
  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        if (surahCtrl.state.audioPlayer.playing)
          MediaControl.pause
        else
          MediaControl.play,
        MediaControl.stop,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 3],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[surahCtrl.state.audioPlayer.processingState]!,
      playing: surahCtrl.state.audioPlayer.playing,
      updatePosition: surahCtrl.state.audioPlayer.position,
      bufferedPosition: surahCtrl.state.audioPlayer.bufferedPosition,
      speed: surahCtrl.state.audioPlayer.speed,
      queueIndex: event.currentIndex,
    );
  }
}
