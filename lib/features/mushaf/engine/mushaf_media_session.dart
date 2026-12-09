import 'package:quran_library/quran_library.dart';

/// The system media session (notification, lock screen, headset buttons)
/// for the reader's recitation.
///
/// The app may run a single audio_service and `quran_library` owns it, so
/// the reader's player borrows it while reciting: the notification shows the
/// verse being recited and its buttons control the reader's player. This
/// also keeps the recitation going with the screen locked or the app in the
/// background.
class MushafMediaSession {
  MushafMediaSession._();

  static void take({
    required Future<void> Function() onPlay,
    required Future<void> Function() onPause,
    required Future<void> Function() onStop,
    required Future<void> Function() onNext,
    required Future<void> Function() onPrevious,
  }) {
    try {
      QuranMediaSession.take(
        ExternalMediaSession(
          onPlay: onPlay,
          onPause: onPause,
          onStop: onStop,
          onNext: onNext,
          onPrevious: onPrevious,
        ),
      );
    } catch (_) {}
  }

  static void update({
    required String id,
    required String title,
    required String subtitle,
    required bool playing,
    required bool loading,
    required Duration position,
    required bool hasNext,
    required bool hasPrevious,
  }) {
    try {
      QuranMediaSession.update(
        item: MediaItem(
          id: id,
          title: title,
          artist: subtitle,
          album: 'القرآن الكريم',
        ),
        playing: playing,
        loading: loading,
        position: position,
        hasNext: hasNext,
        hasPrevious: hasPrevious,
      );
    } catch (_) {}
  }

  static void release() {
    try {
      QuranMediaSession.release();
    } catch (_) {}
  }
}
