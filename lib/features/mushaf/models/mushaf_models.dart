
/// App-side models of the Quran text and Mushaf layout.
///
/// Widgets only ever see these; `MushafEngine` builds them from the
/// `quran_library` data, so the library stays behind one door.
library;

import 'package:thekr_app/core/localization/app_language.dart';

/// A surah as the index, headers and pickers need it.
class MushafSurah {
  final int number;

  /// Arabic name with diacritics, as printed in the Mushaf ("سُورَةُ البَقَرَةِ").
  final String name;

  /// The name without "سورة" and diacritics, for search ("البقرة").
  final String plainName;

  /// The name in Latin letters ("Al-Baqara"), for the other languages.
  final String englishName;
  final int ayahCount;
  final bool isMeccan;
  final int startPage;

  const MushafSurah({
    required this.number,
    required this.name,
    required this.plainName,
    this.englishName = '',
    required this.ayahCount,
    required this.isMeccan,
    required this.startPage,
  });

  /// The name to show: Arabic in Arabic, in Latin letters otherwise.
  String get displayName =>
      AppLanguage.isArabic || englishName.isEmpty ? plainName : englishName;
}

/// Texts about a surah, from the books the library quotes.
class MushafSurahInfo {
  /// Why it is named so, and its other names.
  final String names;
  final String namesSource;

  /// Introduction: where it was revealed, its themes and virtues.
  final String info;
  final String infoSource;

  const MushafSurahInfo({
    required this.names,
    required this.namesSource,
    required this.info,
    required this.infoSource,
  });
}

/// One verse.
class MushafAyah {
  /// Unique number across the Quran (1..6236).
  final int uq;
  final int surah;

  /// Number inside its surah.
  final int number;
  final int page;
  final int juz;

  /// Hizb quarter, 1..240.
  final int quarter;

  /// Uthmani text, to be drawn with the Quran font (`hafs`).
  final String text;

  /// Plain (imla'i) text without diacritics, for search and copy fallback.
  final String plain;

  const MushafAyah({
    required this.uq,
    required this.surah,
    required this.number,
    required this.page,
    required this.juz,
    required this.quarter,
    required this.text,
    required this.plain,
  });

  /// Hizb number, 1..60.
  int get hizb => (quarter - 1) ~/ 4 + 1;

  /// Position inside the hizb: 0 = start, 1 = ¼, 2 = ½, 3 = ¾.
  int get quarterInHizb => (quarter - 1) % 4;

  @override
  bool operator ==(Object other) => other is MushafAyah && other.uq == uq;

  @override
  int get hashCode => uq.hashCode;
}

/// One word of a Mushaf line, as drawn with the page font.
class MushafWord {
  /// Unique number of the verse the word belongs to.
  final int ayahUq;
  final int surah;
  final int ayah;

  /// Position of the word in its verse, from 1.
  final int number;

  /// Glyph codes in the page font.
  final String glyphs;

  /// The last word of its verse: the verse number (in its circle) is drawn
  /// right after it.
  final bool isAyahEnd;

  const MushafWord({
    required this.ayahUq,
    required this.surah,
    required this.ayah,
    required this.number,
    required this.glyphs,
    required this.isAyahEnd,
  });
}

/// A block of a Mushaf page, top to bottom.
sealed class MushafBlock {
  const MushafBlock();
}

/// The decorated surah banner.
class MushafSurahHeader extends MushafBlock {
  final int surah;
  const MushafSurahHeader(this.surah);
}

/// The basmala line above a surah.
class MushafBasmala extends MushafBlock {
  final int surah;
  const MushafBasmala(this.surah);
}

/// One of the 15 printed lines of the page.
class MushafLine extends MushafBlock {
  /// Short lines (end of a surah, pages 1-2) are centered, not justified.
  final bool centered;
  final List<MushafWord> words;

  const MushafLine({required this.centered, required this.words});
}

/// A whole page, ready to draw.
class MushafPageLayout {
  final int page;
  final List<MushafBlock> blocks;

  const MushafPageLayout({required this.page, required this.blocks});
}
