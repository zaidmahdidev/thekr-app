import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:quran_library/quran_library.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// What the verse sheet can show about a word.
enum MushafWordInfoKind {
  meaning(WordInfoKind.meaning),
  tasreef(WordInfoKind.tasreef),
  eerab(WordInfoKind.eerab),
  recitations(WordInfoKind.recitations);

  final WordInfoKind _library;
  const MushafWordInfoKind(this._library);

  String get title => switch (this) {
    meaning => AppLanguage.l10n.wordInfoMeaning,
    tasreef => AppLanguage.l10n.wordInfoTasreef,
    eerab => AppLanguage.l10n.wordInfoEerab,
    recitations => AppLanguage.l10n.wordInfoRecitations,
  };
}

/// Information about one word, ready to show.
class MushafWordInfo {
  /// The word as written in the source.
  final String word;

  /// Raw content; render it with [MushafWordEngine.contentSpan].
  final String content;

  /// For recitations: the word is read differently by the ten readers.
  final bool hasKhilaf;

  const MushafWordInfo({
    required this.word,
    required this.content,
    required this.hasKhilaf,
  });
}

/// One word of a verse with the font of the page it is printed on, for the
/// verse sheet (each word can be tapped).
class MushafSheetWord {
  final MushafWord word;
  final int page;

  const MushafSheetWord(this.word, this.page);
}

/// Word-level features of `quran_library`: meanings, tasreef, i'rab and the
/// ten recitations (downloaded on demand), and word audio.
class MushafWordEngine {
  MushafWordEngine._();

  static WordInfoCtrl get _ctrl => WordInfoCtrl.instance;

  static bool isDownloaded(MushafWordInfoKind kind) {
    try {
      return _ctrl.isKindAvailable(kind._library);
    } catch (_) {
      return false;
    }
  }

  /// Downloads a kind of word data. [onProgress] gets 0..1.
  static Future<bool> download(
    MushafWordInfoKind kind, {
    void Function(double progress)? onProgress,
  }) async {
    StreamSubscription<double>? sub;
    try {
      sub = _ctrl.downloadProgress.stream.listen(
        (p) => onProgress?.call((p / 100).clamp(0.0, 1.0)),
      );
      await _ctrl.downloadKind(kind._library);
      return isDownloaded(kind);
    } catch (e) {
      debugPrint('MushafWordEngine.download($kind) failed: $e');
      return false;
    } finally {
      await sub?.cancel();
    }
  }

  static Future<MushafWordInfo?> info(
    MushafWordInfoKind kind, {
    required int surah,
    required int ayah,
    required int word,
  }) async {
    try {
      final data = await _ctrl.getWordInfo(
        kind: kind._library,
        ref: WordRef(surahNumber: surah, ayahNumber: ayah, wordNumber: word),
      );
      if (data == null) return null;
      return MushafWordInfo(
        word: data.word,
        content: data.content,
        hasKhilaf: data.hasKhilaf,
      );
    } catch (e) {
      debugPrint('MushafWordEngine.info failed: $e');
      return null;
    }
  }

  /// The content of a [MushafWordInfo] as styled text: the sources mark
  /// headings and quotes with `@…/`, `{…}` and `(…)`.
  static TextSpan contentSpan(
    String content, {
    required TextStyle base,
    required TextStyle marked,
  }) {
    try {
      return buildMarkedContentSpan(
        content: content,
        baseStyle: base,
        markedStyle: marked,
      );
    } catch (_) {
      return TextSpan(text: content, style: base);
    }
  }

  /// Recording of a single word (word-by-word audio, streamed).
  static String wordAudioUrl({
    required int surah,
    required int ayah,
    required int word,
  }) {
    String p(int n) => n.toString().padLeft(3, '0');
    return 'https://audio.qurancdn.com/wbw/${p(surah)}_${p(ayah)}_${p(word)}.mp3';
  }

  /// The words of a verse in the Mushaf glyphs, with their page (a verse can
  /// run onto the next page).
  static Future<List<MushafSheetWord>> ayahWords(MushafAyah ayah) async {
    final words = <MushafSheetWord>[];
    for (final page in [ayah.page, ayah.page + 1]) {
      if (page > MushafEngine.pageCount) break;
      final layout = await MushafEngine.loadPage(page);
      if (layout == null) continue;
      for (final block in layout.blocks) {
        if (block is! MushafLine) continue;
        for (final w in block.words) {
          if (w.ayahUq == ayah.uq) {
            words.add(MushafSheetWord(w, page));
          }
        }
      }
      // Stop when the verse ended on this page.
      if (words.isNotEmpty &&
          layout.blocks.whereType<MushafLine>().any(
            (l) => l.words.any((w) => w.ayahUq == ayah.uq && w.isAyahEnd),
          )) {
        break;
      }
    }
    return words;
  }
}
