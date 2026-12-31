import 'package:flutter/material.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// Reading themes of the new reader.
enum MushafTheme {
  cream,
  green,
  sepia,
  dark,
  midnight;

  String get title => switch (this) {
    cream => AppLanguage.l10n.readingThemeCream,
    green => AppLanguage.l10n.readingThemeGreen,
    sepia => AppLanguage.l10n.readingThemeSepia,
    dark => AppLanguage.l10n.readingThemeDark,
    midnight => AppLanguage.l10n.readingThemeMidnight,
  };

  bool get isDark => this == dark || this == midnight;
}

/// Colours of the reader for one [MushafTheme].
///
/// This is the reader's token table: every page, bar and sheet of the new
/// reader takes its colours from here, so they always match the page.
@immutable
class MushafPalette {
  /// The page itself.
  final Color page;

  /// Bars and sheets: the page colour nudged toward the ink.
  final Color surface;

  /// A raised element on [surface] (cards, chips).
  final Color card;
  final Color ink;
  final Color inkMuted;

  /// Brand colour of the reader chrome (bars, active states).
  final Color brand;

  /// Text and icons drawn on [brand].
  final Color onBrand;

  /// Highlight colour (gold), for accents and progress.
  final Color accent;

  /// Header/footer text and ornaments of the page.
  final Color frame;

  /// The verse the user selected.
  final Color selection;

  /// The verse being recited.
  final Color recitation;

  /// Recitation testing: a word said right / with a mistake.
  final Color correct;
  final Color mistake;

  final bool isDark;

  const MushafPalette._({
    required this.page,
    required this.surface,
    required this.card,
    required this.ink,
    required this.inkMuted,
    required this.brand,
    required this.onBrand,
    required this.accent,
    required this.frame,
    required this.selection,
    required this.recitation,
    required this.correct,
    required this.mistake,
    required this.isDark,
  });

  factory MushafPalette.of(MushafTheme theme) {
    switch (theme) {
      case MushafTheme.cream:
        return _light(
          page: const Color(0xFFFFFCF2),
          ink: const Color(0xFF1F1A14),
          brand: const Color(0xFF3E6B48),
          frame: const Color(0xFF8A6D45),
        );
      case MushafTheme.green:
        return _light(
          page: const Color(0xFFF7F4E6),
          ink: const Color(0xFF1B1B12),
          brand: const Color(0xFF4B7F52),
          frame: const Color(0xFF6E7A4A),
        );
      case MushafTheme.sepia:
        return _light(
          page: const Color(0xFFF3E9D2),
          ink: const Color(0xFF3B2E22),
          brand: const Color(0xFF7A5634),
          frame: const Color(0xFF8D6E4F),
        );
      case MushafTheme.dark:
        return _dark(
          page: const Color(0xFF17191C),
          ink: const Color(0xFFEDE8DC),
          brand: const Color(0xFF5E9468),
          frame: const Color(0xFFB59B6E),
        );
      case MushafTheme.midnight:
        return _dark(
          page: const Color(0xFF111A26),
          ink: const Color(0xFFE6ECF2),
          brand: const Color(0xFF4F7EA8),
          frame: const Color(0xFF9FB4C8),
        );
    }
  }

  static MushafPalette _light({
    required Color page,
    required Color ink,
    required Color brand,
    required Color frame,
  }) {
    const accent = Color(0xFFC9A253);
    return MushafPalette._(
      page: page,
      surface: Color.lerp(page, ink, 0.04)!,
      card: Color.lerp(page, ink, 0.08)!,
      ink: ink,
      inkMuted: ink.withValues(alpha: 0.6),
      brand: brand,
      onBrand: const Color(0xFFFFFFFF),
      accent: accent,
      frame: frame,
      selection: accent.withValues(alpha: 0.28),
      recitation: brand.withValues(alpha: 0.18),
      correct: const Color(0xFF2E9E5B).withValues(alpha: 0.22),
      mistake: const Color(0xFFD64545).withValues(alpha: 0.28),
      isDark: false,
    );
  }

  static MushafPalette _dark({
    required Color page,
    required Color ink,
    required Color brand,
    required Color frame,
  }) {
    const accent = Color(0xFFD4B26A);
    return MushafPalette._(
      page: page,
      surface: Color.lerp(page, ink, 0.07)!,
      card: Color.lerp(page, ink, 0.12)!,
      ink: ink,
      inkMuted: ink.withValues(alpha: 0.6),
      brand: brand,
      onBrand: const Color(0xFFFFFFFF),
      accent: accent,
      frame: frame,
      selection: accent.withValues(alpha: 0.26),
      recitation: brand.withValues(alpha: 0.3),
      correct: const Color(0xFF4CC17E).withValues(alpha: 0.3),
      mistake: const Color(0xFFFF6B6B).withValues(alpha: 0.35),
      isDark: true,
    );
  }
}
