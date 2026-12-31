import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/localization/app_language.dart';
import 'package:thekr_app/features/settings/providers/settings_provider.dart';

/// A published translation of a hadith or dhikr, shown unchanged under the
/// Arabic with where it comes from.
class ContentTranslation {
  const ContentTranslation({
    required this.text,
    required this.source,
    this.attribution,
    this.grade,
  });

  final String text;

  /// The publisher, cited as its terms ask (e.g. "HadeethEnc.com").
  final String source;
  final String? attribution;
  final String? grade;
}

/// Translations of the app's Arabic religious texts, from trusted
/// publishers only. The Quran is never translated here.
///
/// Each language has its own file in `assets/translations/`, keyed by the
/// Arabic text written plainly (no diacritics, one form of each letter,
/// letters only), its first 60 letters. A text with no published
/// translation simply has none.
class ContentTranslations {
  ContentTranslations._(this._entries);

  final Map<String, ContentTranslation> _entries;

  static const _sources = {'hadeethenc': 'HadeethEnc.com'};

  static Future<ContentTranslations> load(String language) async {
    final entries = <String, ContentTranslation>{};
    if (language == 'ar') return ContentTranslations._(entries);
    for (final MapEntry(key: file, value: source) in _sources.entries) {
      try {
        final raw = await rootBundle.loadString(
          'assets/translations/${file}_$language.json',
        );
        final data = json.decode(raw) as Map<String, dynamic>;
        for (final MapEntry(:key, :value) in data.entries) {
          final v = value as Map<String, dynamic>;
          entries[key] = ContentTranslation(
            text: v['text'] as String,
            source: source,
            attribution: v['attribution'] as String?,
            grade: v['grade'] as String?,
          );
        }
      } catch (_) {
        // No file for this language yet.
      }
    }
    return ContentTranslations._(entries);
  }

  /// The translation of [arabic], if one was published. A text that opens
  /// with a heading ("الحديث الأول" and a blank line) is also looked up
  /// without it.
  ContentTranslation? of(String arabic) {
    if (_entries.isEmpty) return null;
    final direct = _entries[keyOf(arabic)];
    if (direct != null) return direct;
    final split = arabic.indexOf('\n\n');
    return split < 0 ? null : _entries[keyOf(arabic.substring(split + 2))];
  }

  static final _marks = RegExp('[ً-ٰٟـۖ-ۭ]');
  static final _alef = RegExp('[أإآٱ]');
  static final _notLetter = RegExp('[^ء-ي]');

  static String keyOf(String text) {
    final plain = text
        .replaceAll(_marks, '')
        .replaceAll(_alef, 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll(_notLetter, '');
    return plain.length > 60 ? plain.substring(0, 60) : plain;
  }
}

/// The translations for the app's current language.
final contentTranslationsProvider = FutureProvider<ContentTranslations>((ref) {
  ref.watch(settingsProvider.select((s) => s.languageCode));
  return ContentTranslations.load(AppLanguage.code);
});
