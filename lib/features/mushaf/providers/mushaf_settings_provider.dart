import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// How the pages move: turned sideways like a book, or scrolled down one
/// under the other.
enum MushafPageFlow {
  horizontal,
  vertical;

  String get title => switch (this) {
    horizontal => AppLanguage.l10n.qHorizontal,
    vertical => AppLanguage.l10n.pageFlowVertical,
  };
}

/// Reading preferences of the new reader, kept on the device.
class MushafSettings {
  final MushafTheme theme;

  /// Colour the letters by tajweed rules.
  final bool tajweed;

  /// Keep the screen on while the reader is open.
  final bool keepAwake;

  /// Pages turned sideways, or scrolled down.
  final MushafPageFlow pageFlow;

  const MushafSettings({
    this.theme = MushafTheme.cream,
    this.tajweed = true,
    this.keepAwake = true,
    this.pageFlow = MushafPageFlow.horizontal,
  });

  MushafPalette get palette => MushafPalette.of(theme);

  MushafSettings copyWith({
    MushafTheme? theme,
    bool? tajweed,
    bool? keepAwake,
    MushafPageFlow? pageFlow,
  }) => MushafSettings(
    theme: theme ?? this.theme,
    tajweed: tajweed ?? this.tajweed,
    keepAwake: keepAwake ?? this.keepAwake,
    pageFlow: pageFlow ?? this.pageFlow,
  );
}

class MushafSettingsNotifier extends StateNotifier<MushafSettings> {
  MushafSettingsNotifier() : super(_read());

  static const _themeKey = 'mushaf.theme';
  static const _lightThemeKey = 'mushaf.lightTheme';
  static const _tajweedKey = 'mushaf.tajweed';
  static const _awakeKey = 'mushaf.keepAwake';
  static const _flowKey = 'mushaf.pageFlow';

  static MushafTheme? _themeAt(Object? index) =>
      index is int && index >= 0 && index < MushafTheme.values.length
      ? MushafTheme.values[index]
      : null;

  static bool _bool(String key, bool fallback) {
    final v = CacheHelper.getData(key: key);
    return v is bool ? v : fallback;
  }

  static MushafSettings _read() => MushafSettings(
    theme: _themeAt(CacheHelper.getData(key: _themeKey)) ?? MushafTheme.cream,
    tajweed: _bool(_tajweedKey, true),
    keepAwake: _bool(_awakeKey, true),
    pageFlow: MushafPageFlow.values.firstWhere(
      (f) => f.name == CacheHelper.getData(key: _flowKey),
      orElse: () => MushafPageFlow.horizontal,
    ),
  );

  void setTheme(MushafTheme theme) {
    state = state.copyWith(theme: theme);
    CacheHelper.saveData(key: _themeKey, value: theme.index);
    // Remember the last light theme, so night mode toggles back to it.
    if (!theme.isDark) {
      CacheHelper.saveData(key: _lightThemeKey, value: theme.index);
    }
  }

  /// Switches between the last light theme the user chose and night.
  void toggleNight() {
    if (state.theme.isDark) {
      setTheme(
        _themeAt(CacheHelper.getData(key: _lightThemeKey)) ?? MushafTheme.cream,
      );
    } else {
      setTheme(MushafTheme.dark);
    }
  }

  void setTajweed(bool value) {
    state = state.copyWith(tajweed: value);
    CacheHelper.saveData(key: _tajweedKey, value: value);
  }

  void setPageFlow(MushafPageFlow value) {
    state = state.copyWith(pageFlow: value);
    CacheHelper.saveData(key: _flowKey, value: value.name);
  }

  /// Back to how the reader came: every reading setting, and the pages'
  /// text size (pinched).
  void reset() {
    state = const MushafSettings();
    for (final key in [
      _themeKey,
      _lightThemeKey,
      _tajweedKey,
      _awakeKey,
      _flowKey,
    ]) {
      CacheHelper.removeData(key: key);
    }
  }

  void setKeepAwake(bool value) {
    state = state.copyWith(keepAwake: value);
    CacheHelper.saveData(key: _awakeKey, value: value);
  }
}

final mushafSettingsProvider =
    StateNotifierProvider<MushafSettingsNotifier, MushafSettings>(
      (ref) => MushafSettingsNotifier(),
    );

final mushafPaletteProvider = Provider<MushafPalette>(
  (ref) => MushafPalette.of(
    ref.watch(mushafSettingsProvider.select((s) => s.theme)),
  ),
);
