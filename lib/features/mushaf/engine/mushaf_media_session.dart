import 'package:thekr_app/core/services/app_media_session.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// The recitation's part of the app's media session (the notification, the
/// lock screen and the headset buttons): it holds the session while
/// reciting, shows the verse with the app's cover and a seek bar, and its
/// buttons drive the reader's player. Another player taking the session
/// (the radio) silences its updates.
class MushafMediaSession {
  MushafMediaSession._();

  static const _cover = 'assets/images/logo.png';

  static AppMediaSession? _session;
  static Uri? _artwork;

  static void take({
    required Future<void> Function() onPlay,
    required Future<void> Function() onPause,
    required Future<void> Function() onStop,
    required Future<void> Function() onNext,
    required Future<void> Function() onPrevious,
    required Future<void> Function(Duration position) onSeek,
  }) {
    _session = AppMediaSession.take(
      onPlay: onPlay,
      onPause: onPause,
      onStop: onStop,
      onNext: onNext,
      onPrevious: onPrevious,
      onSeek: onSeek,
    );
    // The cover file is ready by the next update.
    AppMediaSession.artwork(_cover).then((uri) => _artwork = uri);
  }

  static void update({
    required String id,
    required String title,
    required String subtitle,
    required bool playing,
    required bool loading,
    required Duration position,
    required Duration? duration,
    required double speed,
    required bool hasNext,
    required bool hasPrevious,
  }) {
    _session?.update(
      id: id,
      title: title,
      subtitle: subtitle,
      album: AppLanguage.l10n.featureQuran,
      artwork: _artwork,
      playing: playing,
      loading: loading,
      position: position,
      duration: duration,
      speed: speed,
      canSeek: true,
      hasNext: hasNext,
      hasPrevious: hasPrevious,
    );
  }

  static void release() {
    _session?.release();
    _session = null;
  }
}
