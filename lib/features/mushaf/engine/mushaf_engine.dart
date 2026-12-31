import 'dart:async';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:quran_library/quran_library.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_tajweed_rule.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// The only door between the new reader and `quran_library`.
///
/// Everything the reader needs from the library (text, page layout, fonts,
/// and later audio, tafsir and word info) goes through here and comes out as
/// the app models in `mushaf_models.dart`. Widgets never import the library.
/// Every call is guarded: a library failure degrades a feature, it does not
/// crash the reader.
class MushafEngine {
  MushafEngine._();

  static const int pageCount = 604;
  static const int surahCount = 114;
  static const int juzCount = 30;

  /// Verses in the Quran.
  static const int ayahCount = 6236;

  static QuranCtrl get _ctrl => QuranCtrl.instance;

  static Future<void>? _ready;
  static List<MushafSurah>? _surahs;
  static final Map<int, MushafPageLayout> _layouts = {};

  // ------------------------------------------------------------ lifecycle

  /// Completes once the Quran text and surah data are in memory. Safe to call
  /// any number of times.
  static Future<void> ready() => _ready ??= () async {
    try {
      await _ctrl.ensureCoreDataLoaded();
    } catch (e, st) {
      debugPrint('MushafEngine.ready failed: $e\n$st');
    }
  }();

  static bool get isReady {
    try {
      return _ctrl.state.allAyahs.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------- text

  static List<MushafSurah> surahs() => _surahs ??= _buildSurahs();

  static List<MushafSurah> _buildSurahs() {
    try {
      final names = _ctrl.surahsList;
      final result = <MushafSurah>[];
      for (final s in _ctrl.surahs) {
        final meta = names.where((n) => n.number == s.surahNumber).firstOrNull;
        result.add(
          MushafSurah(
            number: s.surahNumber,
            name: s.arabicName,
            plainName: _displayName(s.arabicName),
            englishName: s.englishName,
            ayahCount: meta?.ayahsNumber ?? s.ayahs.length,
            isMeccan: _isMeccan(meta?.revelationType ?? s.revelationType),
            startPage: s.ayahs.isEmpty ? 1 : s.ayahs.first.page,
          ),
        );
      }
      return result;
    } catch (e) {
      debugPrint('MushafEngine.surahs failed: $e');
      return const [];
    }
  }

  /// Surah [number]'s name in the app's language; [fallback] when the
  /// Quran data is not read yet.
  static String surahName(int number, {String fallback = ''}) {
    final all = surahs();
    if (number < 1 || number > all.length) return fallback;
    return all[number - 1].displayName;
  }

  /// About a surah: its names and its introduction, each with its source.
  static MushafSurahInfo? surahInfo(int number) {
    try {
      final s = _ctrl.surahsList[number - 1];
      return MushafSurahInfo(
        names: s.surahNames.trim(),
        namesSource: s.surahNamesFromBook.trim(),
        info: s.surahInfo.trim(),
        infoSource: s.surahInfoFromBook.trim(),
      );
    } catch (_) {
      return null;
    }
  }

  static MushafSurah? surah(int number) {
    final all = surahs();
    if (number < 1 || number > all.length) return null;
    return all[number - 1];
  }

  /// "سُورَةُ ٱلْبَقَرَةِ" -> "البقرة": diacritics off, wasla alef as a
  /// plain alef, and the word "سورة" dropped. Letters are kept as written
  /// (unlike [plain], which is for comparisons).
  static String _displayName(String name) {
    final bare = name
        .replaceAll(RegExp('[ؐ-ًؚ-ٰٟۖ-ۭـ]'), '')
        .replaceAll('ٱ', 'ا')
        .trim();
    return bare.replaceFirst(RegExp(r'^سورة\s+'), '').trim();
  }

  /// The library spells the place of revelation in Arabic in some data and
  /// in English in the rest.
  static bool _isMeccan(String? type) {
    final t = (type ?? '').trim().toLowerCase();
    return t.contains('mecc') || t.contains('مك');
  }

  static MushafAyah _fromModel(AyahModel a) => MushafAyah(
    uq: a.ayahUQNumber,
    surah: a.surahNumber ?? 0,
    number: a.ayahNumber,
    page: a.page,
    juz: a.juz,
    quarter: a.hizb ?? a.quarter ?? 1,
    text: a.text,
    plain: a.ayaTextEmlaey,
  );

  static MushafAyah? ayah(int uq) {
    try {
      final a = _ctrl.getAyahByUq(uq);
      return a.ayahUQNumber == 0 ? null : _fromModel(a);
    } catch (_) {
      return null;
    }
  }

  static MushafAyah? ayahOf(int surah, int number) {
    try {
      final uq = _ctrl.getAyahUnqNumberBySurahAndAyahNumber(surah, number);
      return ayah(uq);
    } catch (_) {
      return null;
    }
  }

  static List<MushafAyah> ayahsOfPage(int page) {
    try {
      return _ctrl.state.pages[page - 1].map(_fromModel).toList();
    } catch (_) {
      return const [];
    }
  }

  static List<MushafAyah> ayahsOfSurah(int surah) {
    try {
      return _ctrl.surahs[surah - 1].ayahs.map(_fromModel).toList();
    } catch (_) {
      return const [];
    }
  }

  /// First verse of the page; null when the data is not loaded.
  static MushafAyah? firstAyahOfPage(int page) {
    final ayahs = ayahsOfPage(page);
    return ayahs.isEmpty ? null : ayahs.first;
  }

  /// Surah the page starts in.
  static int surahOfPage(int page) => firstAyahOfPage(page)?.surah ?? 1;

  static int juzOfPage(int page) => firstAyahOfPage(page)?.juz ?? 1;

  /// Highest hizb quarter reached on the page.
  static int quarterOfPage(int page) {
    final ayahs = ayahsOfPage(page);
    if (ayahs.isEmpty) return 1;
    return ayahs.map((a) => a.quarter).reduce((a, b) => a > b ? a : b);
  }

  /// First page of each juz, 1..30.
  static int startPageOfJuz(int juz) {
    try {
      return _ctrl.getJuzStartPage(juz).page;
    } catch (_) {
      return 1;
    }
  }

  /// First verse of each hizb quarter, 1..240, in order.
  static List<MushafAyah> quarterStarts() {
    try {
      final starts = <MushafAyah>[];
      var last = 0;
      for (final a in _ctrl.state.allAyahs) {
        final q = a.hizb ?? 0;
        if (q != last) {
          starts.add(_fromModel(a));
          last = q;
        }
      }
      return starts;
    } catch (_) {
      return const [];
    }
  }

  /// All verses, in order (for search).
  static List<MushafAyah> allAyahs() {
    try {
      return _ctrl.state.allAyahs.map(_fromModel).toList();
    } catch (_) {
      return const [];
    }
  }

  /// [text] without Arabic diacritics and tatweel, with alef / ta marbuta /
  /// alef maqsura forms unified, for comparisons.
  static String plain(String text) {
    return text
        .replaceAll(RegExp('[ؐ-ًؚ-ٰٟۖ-ۭـ]'), '')
        .replaceAll(RegExp('[أإآٱ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');
  }

  // -------------------------------------------------------------- tajweed

  /// The colours of the tajweed pages and what each one means. The page
  /// fonts follow the Dar al-Maarifah tajweed Mushaf, and these colours are
  /// read from the rendered pages themselves (the same on light and dark
  /// pages), so the guide shows exactly what the reader sees. (The
  /// library's own legend uses another scheme and does not match them.)
  ///
  /// Each rule's example is a word on page 2 or 3 where that colour was
  /// seen on the rendered page.
  static List<MushafTajweedRule> tajweedGuide() => [
    MushafTajweedRule(
      color: const Color(0xFFB50000),
      short: AppLanguage.l10n.tajweedLazimShort,
      title: AppLanguage.l10n.tajweedLazimTitle,
      hint: AppLanguage.l10n.tajweedLazimHint,
      example: (surah: 2, ayah: 1, from: 1, to: 1),
    ),
    MushafTajweedRule(
      color: const Color(0xFFF40000),
      short: AppLanguage.l10n.tajweedMuttasilShort,
      title: AppLanguage.l10n.tajweedMuttasilTitle,
      hint: AppLanguage.l10n.tajweedMuttasilHint,
      example: (surah: 2, ayah: 4, from: 3, to: 4),
    ),
    MushafTajweedRule(
      color: const Color(0xFFFF7B00),
      short: AppLanguage.l10n.tajweedJaizShort,
      title: AppLanguage.l10n.tajweedJaizTitle,
      hint: AppLanguage.l10n.tajweedJaizHint,
      example: (surah: 2, ayah: 3, from: 8, to: 8),
    ),
    MushafTajweedRule(
      color: const Color(0xFFCE9E00),
      short: AppLanguage.l10n.tajweedTwoShort,
      title: AppLanguage.l10n.tajweedTwoTitle,
      hint: AppLanguage.l10n.tajweedTwoHint,
      example: (surah: 2, ayah: 2, from: 1, to: 1),
    ),
    MushafTajweedRule(
      color: const Color(0xFF09B000),
      short: AppLanguage.l10n.tajweedGhunnaShort,
      title: AppLanguage.l10n.tajweedGhunnaTitle,
      hint: AppLanguage.l10n.tajweedGhunnaHint,
      example: (surah: 2, ayah: 3, from: 6, to: 6),
    ),
    MushafTajweedRule(
      color: const Color(0xFF2FADFF),
      short: AppLanguage.l10n.tajweedQalqalaShort,
      title: AppLanguage.l10n.tajweedQalqalaTitle,
      hint: AppLanguage.l10n.tajweedQalqalaHint,
      example: (surah: 2, ayah: 3, from: 7, to: 7),
    ),
    MushafTajweedRule(
      color: const Color(0xFF3F48E6),
      short: AppLanguage.l10n.tajweedTafkhimShort,
      title: AppLanguage.l10n.tajweedTafkhimTitle,
      hint: AppLanguage.l10n.tajweedTafkhimHint,
      example: (surah: 2, ayah: 2, from: 4, to: 4),
    ),
    MushafTajweedRule(
      color: const Color(0xFFA5A5A5),
      short: AppLanguage.l10n.tajweedSilentShort,
      title: AppLanguage.l10n.tajweedSilentTitle,
      hint: AppLanguage.l10n.tajweedSilentHint,
      example: (surah: 2, ayah: 3, from: 3, to: 3),
    ),
  ];

  // --------------------------------------------------------------- layout

  /// Font family of the page in the given look. Call after [loadPage].
  static String fontFamily(
    int page, {
    required bool dark,
    required bool tajweed,
  }) {
    final i = page - 1;
    if (tajweed) {
      return dark
          ? QuranFontsService.getDarkFontFamily(i)
          : QuranFontsService.getFontFamily(i);
    }
    return dark
        ? QuranFontsService.getNoTajweedDarkFontFamily(i)
        : QuranFontsService.getNoTajweedFontFamily(i);
  }

  /// Layout already in memory, or null (then call [loadPage]).
  static MushafPageLayout? cachedPage(int page) => _layouts[page];

  /// The page's lines and its font, loaded and registered. The font load is
  /// the slow part (unzip + register), so neighbours are prefetched by the
  /// reader with [prefetch].
  static Future<MushafPageLayout?> loadPage(int page) async {
    final cached = _layouts[page];
    if (cached != null && QuranFontsService.isPageReady(page)) return cached;
    try {
      await ready();
      await QuranFontsService.ensurePagesLoaded(page, radius: 0);
      var blocks = _ctrl.getQpcLayoutBlocksForPageSync(page);
      if (blocks.isEmpty) {
        await _ctrl.prewarmQpcV4Pages(page - 1);
        blocks = _ctrl.getQpcLayoutBlocksForPageSync(page);
      }
      if (blocks.isEmpty) return null;
      final layout = MushafPageLayout(page: page, blocks: _mapBlocks(blocks));
      _layouts[page] = layout;
      return layout;
    } catch (e, st) {
      debugPrint('MushafEngine.loadPage($page) failed: $e\n$st');
      return null;
    }
  }

  static Timer? _prefetchTimer;
  static int _prefetchRun = 0;

  /// Readies the pages around [page] so turning to them is instant. It
  /// waits until the page has settled (a page change is reported mid-swipe,
  /// and loading then would stutter the swipe), then loads one page after
  /// another, nearest first; a newer page change cancels what is left.
  static void prefetch(int page, {int radius = 2}) {
    _prefetchTimer?.cancel();
    final run = ++_prefetchRun;
    _prefetchTimer = Timer(const Duration(milliseconds: 450), () async {
      for (var d = 1; d <= radius; d++) {
        for (final p in [page + d, page - d]) {
          if (run != _prefetchRun) return;
          if (p >= 1 && p <= pageCount) await loadPage(p);
        }
      }
    });
  }

  static List<MushafBlock> _mapBlocks(List<QpcV4RenderBlock> blocks) {
    final result = <MushafBlock>[];
    for (final b in blocks) {
      switch (b) {
        case QpcV4SurahHeaderBlock():
          result.add(MushafSurahHeader(b.surahNumber));
        case QpcV4BasmallahBlock():
          result.add(MushafBasmala(b.surahNumber));
        case QpcV4AyahLineBlock():
          result.add(
            MushafLine(
              centered: b.isCentered,
              words: [
                for (final s in b.segments)
                  MushafWord(
                    ayahUq: s.ayahUq,
                    surah: s.surahNumber,
                    ayah: s.ayahNumber,
                    number: s.wordNumber,
                    glyphs: s.glyphs,
                    isAyahEnd: s.isAyahEnd,
                  ),
              ],
            ),
          );
        default:
          break;
      }
    }
    return result;
  }
}

/// Fonts and images of the Mushaf decoration that ship with `quran_library`.
class MushafAssets {
  MushafAssets._();

  static const String package = 'quran_library';

  /// Artwork of the surah banner's frame (recoloured per theme).
  static const String surahBanner =
      'packages/quran_library/assets/svg/surahSvgBannerDark.svg';

  /// Font whose glyph for "N" is the calligraphy of surah N's name.
  static const String surahNameFont = 'surahName';

  /// Font of the basmala calligraphy.
  static const String basmalaFont = 'bismillah';

  /// Basmala glyphs: al-Baqarah and two short surahs use their own forms.
  static String basmalaGlyphs(int surah) => surah == 2
      ? 'ﲚﲛﲞﲤ'
      : (surah == 95 || surah == 97)
      ? 'ﭗﲫﲮﲴ'
      : 'ﲪﲫﲮﲴ';

  /// Font of the verse number in its ornamental circle.
  static const String ayahNumberFont = 'ayahNumber';

  /// Text of a verse-end marker in [ayahNumberFont] (Arabic-Indic digits,
  /// followed by narrow spaces as the library lays it out).
  static String ayahNumberGlyphs(int number) {
    const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    final arabic = number
        .toString()
        .split('')
        .map((c) => digits[int.parse(c)])
        .join();
    return '$arabic  ';
  }

  /// Font for Uthmani text outside the page layout (sheets, cards).
  static const String hafsFont = 'hafs';
}
