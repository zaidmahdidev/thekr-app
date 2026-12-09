import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/services/cache_helper.dart';

/// How the reader shows the Quran.
enum MushafDisplayMode {
  /// Mushaf pages, turned sideways.
  page,

  /// Verse by verse, scrolled down, with the tafsir under each verse.
  list,
}

class MushafDisplayModeNotifier extends StateNotifier<MushafDisplayMode> {
  MushafDisplayModeNotifier() : super(_read());

  static const _key = 'mushaf.displayMode';

  static MushafDisplayMode _read() {
    final v = CacheHelper.getData(key: _key);
    return v is int && v >= 0 && v < MushafDisplayMode.values.length
        ? MushafDisplayMode.values[v]
        : MushafDisplayMode.page;
  }

  void set(MushafDisplayMode mode) {
    state = mode;
    CacheHelper.saveData(key: _key, value: mode.index);
  }

  void toggle() => set(
    state == MushafDisplayMode.page
        ? MushafDisplayMode.list
        : MushafDisplayMode.page,
  );
}

final mushafDisplayModeProvider =
    StateNotifierProvider<MushafDisplayModeNotifier, MushafDisplayMode>(
      (ref) => MushafDisplayModeNotifier(),
    );

/// Auto-scroll: the text moves up by itself at the chosen speed.
class MushafAutoScroll {
  final bool active;
  final bool paused;

  /// 1 (slow) .. 10 (fast).
  final int speed;

  const MushafAutoScroll({
    this.active = false,
    this.paused = false,
    this.speed = 3,
  });

  bool get running => active && !paused;

  /// Logical pixels per second for [speed].
  double get pixelsPerSecond => 4.0 * speed;

  MushafAutoScroll copyWith({bool? active, bool? paused, int? speed}) =>
      MushafAutoScroll(
        active: active ?? this.active,
        paused: paused ?? this.paused,
        speed: speed ?? this.speed,
      );
}

class MushafAutoScrollNotifier extends StateNotifier<MushafAutoScroll> {
  MushafAutoScrollNotifier() : super(MushafAutoScroll(speed: _readSpeed()));

  static const _speedKey = 'mushaf.autoScrollSpeed';

  static int _readSpeed() {
    final v = CacheHelper.getData(key: _speedKey);
    return v is int && v >= 1 && v <= 10 ? v : 3;
  }

  void start() => state = state.copyWith(active: true, paused: false);

  void stop() => state = state.copyWith(active: false, paused: false);

  void togglePause() {
    if (state.active) state = state.copyWith(paused: !state.paused);
  }

  void pause() {
    if (state.active) state = state.copyWith(paused: true);
  }

  void setSpeed(int speed) {
    state = state.copyWith(speed: speed.clamp(1, 10));
    CacheHelper.saveData(key: _speedKey, value: state.speed);
  }
}

final mushafAutoScrollProvider =
    StateNotifierProvider<MushafAutoScrollNotifier, MushafAutoScroll>(
      (ref) => MushafAutoScrollNotifier(),
    );
