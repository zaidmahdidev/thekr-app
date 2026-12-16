import 'dart:async';

/// One of the app's players (the Quran recitation, the radio), as the app
/// sees it: whether it sounds, and how to stop, pause and resume it.
class AppAudioSource {
  const AppAudioSource({
    required this.id,
    required this.isPlaying,
    required this.stop,
    required this.pause,
    required this.resume,
  });

  final String id;
  final bool Function() isPlaying;

  /// Ends it for good (its notification goes too).
  final Future<void> Function() stop;

  /// Holds it for a moment ([AppAudio.interject]).
  final Future<void> Function() pause;
  final Future<void> Function() resume;
}

/// The app plays one thing at a time, as a music app does.
///
/// A player [claim]s the sound before it starts, and every other player
/// stops: the radio stops the Quran and the Quran stops the radio, and the
/// notification belongs to the one that plays. A short sound (a word, a
/// reciter's sample, a muezzin's voice) [interject]s instead: what plays
/// pauses, and comes back when the short sound is over.
class AppAudio {
  AppAudio._();

  static final Map<String, AppAudioSource> _sources = {};

  /// The source the short sounds paused, to resume when the last ends.
  static AppAudioSource? _held;

  /// Short sounds still going (a second word tapped before the first ends).
  static int _interjections = 0;

  static void register(AppAudioSource source) => _sources[source.id] = source;

  static void unregister(String id) {
    _sources.remove(id);
    if (_held?.id == id) _held = null;
  }

  /// [id] is about to play: every other player stops.
  static Future<void> claim(String id) async {
    // A source starting for real is not resumed later by a short sound.
    _held = null;
    _interjections = 0;
    for (final source in [..._sources.values]) {
      if (source.id == id) continue;
      try {
        await source.stop();
      } catch (_) {}
    }
  }

  /// A short sound starts: the player that sounds now pauses. Returns what
  /// to call when the short sound ends; the player comes back when the last
  /// of the short sounds has ended. Each returned callback works once.
  static Future<void Function()> interject() async {
    _interjections++;
    AppAudioSource? playing;
    for (final source in _sources.values) {
      if (source.isPlaying()) playing = source;
    }
    if (playing != null) {
      _held = playing;
      try {
        await playing.pause();
      } catch (_) {}
    }
    var done = false;
    return () {
      if (done) return;
      done = true;
      _interjections = (_interjections - 1).clamp(0, 1 << 30);
      if (_interjections == 0) _resumeHeld();
    };
  }

  static void _resumeHeld() {
    final held = _held;
    _held = null;
    if (held == null || !_sources.containsKey(held.id)) return;
    unawaited(held.resume().catchError((_) {}));
  }
}
