import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:quran_library/quran_library.dart';

/// The app's single system media session: the playing notification, the
/// lock screen and the headset buttons. One player holds it at a time (see
/// `AppAudio`): it [take]s it, keeps it current with [update], and
/// [release]s it when it stops. An update or release from a player that
/// has lost it to another does nothing, so players never fight over it.
///
/// It runs on the `audio_service` session that `quran_library` sets up (an
/// app may have only one), on Android and iOS alike.
class AppMediaSession {
  AppMediaSession._(this._session);

  final ExternalMediaSession _session;

  /// The app owns the session: nothing of the library's own player shows in
  /// it. Called once at startup.
  static void install() {
    try {
      QuranMediaSession.exclusive = true;
    } catch (_) {}
  }

  /// Takes the session; its buttons call these until [release].
  static AppMediaSession take({
    required Future<void> Function() onPlay,
    required Future<void> Function() onPause,
    required Future<void> Function() onStop,
    Future<void> Function()? onNext,
    Future<void> Function()? onPrevious,
    Future<void> Function(Duration position)? onSeek,
  }) {
    final session = ExternalMediaSession(
      onPlay: onPlay,
      onPause: onPause,
      onStop: onStop,
      onNext: onNext,
      onPrevious: onPrevious,
      onSeek: onSeek,
    );
    try {
      QuranMediaSession.take(session);
    } catch (_) {}
    return AppMediaSession._(session);
  }

  /// Still the one shown.
  bool get isCurrent {
    try {
      return identical(QuranMediaSession.current, _session);
    } catch (_) {
      return false;
    }
  }

  /// What plays and how: the notification and lock screen follow. A
  /// [duration] with [canSeek] shows a seek bar; a live stream has neither.
  void update({
    required String id,
    required String title,
    required String subtitle,
    required String album,
    required bool playing,
    required bool loading,
    Uri? artwork,
    Duration? duration,
    Duration position = Duration.zero,
    double speed = 1,
    bool canSeek = false,
    bool hasNext = false,
    bool hasPrevious = false,
  }) {
    try {
      QuranMediaSession.update(
        owner: _session,
        item: MediaItem(
          id: id,
          title: title,
          artist: subtitle,
          album: album,
          artUri: artwork,
          duration: duration,
        ),
        playing: playing,
        loading: loading,
        position: position,
        speed: speed,
        canSeek: canSeek && duration != null,
        hasNext: hasNext,
        hasPrevious: hasPrevious,
      );
    } catch (_) {}
  }

  /// Gives the session up: its notification goes (if it still holds it).
  void release() {
    try {
      QuranMediaSession.release(owner: _session);
    } catch (_) {}
  }

  static final Map<String, Future<Uri?>> _artwork = {};

  /// A picture of the app's [asset] as a file the system can show as the
  /// notification's cover (it reads covers from files, not app assets).
  /// Written once per run of the app, then reused.
  static Future<Uri?> artwork(String asset) => _artwork.putIfAbsent(
    asset,
    () async {
      try {
        final dir = await getApplicationSupportDirectory();
        final file = File('${dir.path}/media_art_${asset.split('/').last}');
        final data = await rootBundle.load(asset);
        // Rewritten when the picture changed in an update of the app.
        if (!await file.exists() || await file.length() != data.lengthInBytes) {
          await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
        }
        return file.uri;
      } catch (e) {
        debugPrint('AppMediaSession.artwork($asset) failed: $e');
        _artwork.remove(asset);
        return null;
      }
    },
  );
}
