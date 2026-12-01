import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/features/settings/models/athan_voice.dart';

/// Plays a muezzin's recording so the user can hear it before choosing.
abstract class AthanPreviewPlayer {
  /// The id of the voice playing now, or null.
  ValueListenable<String?> get playing;

  /// Plays [voice], or stops it if it is the one playing.
  Future<void> toggle(AthanVoice voice);

  Future<void> stop();

  void dispose();
}

/// Plays the very file the notification will use, from the app's `res/raw`,
/// through a small piece of Android code (so the file is not stored twice).
class PlatformAthanPreviewPlayer implements AthanPreviewPlayer {
  PlatformAthanPreviewPlayer() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'completed' && call.arguments == _playing.value) {
        _playing.value = null;
      }
    });
  }

  static const MethodChannel _channel = MethodChannel('thekr/athan_preview');

  final ValueNotifier<String?> _playing = ValueNotifier<String?>(null);

  @override
  ValueListenable<String?> get playing => _playing;

  @override
  Future<void> toggle(AthanVoice voice) async {
    if (_playing.value == voice.id) {
      await stop();
      return;
    }
    try {
      await _channel.invokeMethod<void>('play', {'raw': voice.rawName});
      _playing.value = voice.id;
    } catch (_) {
      _playing.value = null; // the file is missing, or no sound could start
    }
  }

  @override
  Future<void> stop() async {
    _playing.value = null;
    try {
      await _channel.invokeMethod<void>('stop');
    } catch (_) {}
  }

  @override
  void dispose() {
    stop();
    _channel.setMethodCallHandler(null);
    _playing.dispose();
  }
}

final athanPreviewProvider = Provider<AthanPreviewPlayer>((ref) {
  final player = PlatformAthanPreviewPlayer();
  ref.onDispose(player.dispose);
  return player;
});
