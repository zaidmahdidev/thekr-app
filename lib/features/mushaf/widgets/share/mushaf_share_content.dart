import 'dart:math' as math;

import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/utils/constants/app_constants.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tafsir_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// One book's explanation of a verse, for sharing.
class MushafShareTafsir {
  final String book;
  final String text;

  /// This piece continues the same book's text from the previous image.
  final bool continued;

  const MushafShareTafsir(this.book, this.text, {this.continued = false});
}

/// A verse with the explanations chosen to go with it.
class MushafShareVerse {
  final MushafAyah ayah;
  final List<MushafShareTafsir> tafsirs;

  /// False on an image that only continues this verse's tafsir.
  final bool showAyah;

  const MushafShareVerse(this.ayah, this.tafsirs, {this.showAyah = true});
}

/// What is being shared: a range of verses, each with the chosen tafsirs in
/// the order the user picked them.
class MushafShareContent {
  final List<MushafShareVerse> verses;

  const MushafShareContent(this.verses);

  /// Most verses a single share may hold, so images and messages stay
  /// readable.
  static const maxVerses = 50;

  /// Reads the verses [fromUq]..[toUq] and their tafsir in [books].
  static Future<MushafShareContent> load({
    required int fromUq,
    required int toUq,
    required List<MushafTafsirSource> books,
  }) async {
    final verses = <MushafShareVerse>[];
    // Each book's text for the verse before.
    final lastText = <String, String?>{};
    for (var uq = fromUq; uq <= toUq && verses.length < maxVerses; uq++) {
      final ayah = MushafEngine.ayah(uq);
      if (ayah == null) continue;
      final tafsirs = <MushafShareTafsir>[];
      for (final book in books) {
        final text = await MushafTafsirEngine.textOf(
          book,
          surah: ayah.surah,
          ayah: ayah.number,
        );
        // A commentary shared with the verse before is shared once.
        if (text != null && text != lastText[book.id]) {
          tafsirs.add(MushafShareTafsir(book.name, text));
        }
        lastText[book.id] = text;
      }
      verses.add(MushafShareVerse(ayah, tafsirs));
    }
    return MushafShareContent(verses);
  }

  bool get isEmpty => verses.isEmpty;

  /// "[البقرة: 1-5]", "[البقرة: 255]", or across surahs
  /// "[الفاتحة: 7 - البقرة: 2]".
  String get reference {
    final first = verses.first.ayah;
    final last = verses.last.ayah;
    String name(int s) => MushafEngine.surah(s)?.plainName ?? '';
    if (first.uq == last.uq) {
      return '[${name(first.surah)}: ${AppDigits.of(first.number)}]';
    }
    if (first.surah == last.surah) {
      return '[${name(first.surah)}: ${AppDigits.of(first.number)}-'
          '${AppDigits.of(last.number)}]';
    }
    return '[${name(first.surah)}: ${AppDigits.of(first.number)} - '
        '${name(last.surah)}: ${AppDigits.of(last.number)}]';
  }

  /// The message to send as text.
  String toText({required bool signature}) {
    final out = StringBuffer();
    out.writeln(
      verses
          .map((v) => '﴿${v.ayah.text}﴾ (${AppDigits.of(v.ayah.number)})')
          .join(' '),
    );
    out.writeln(reference);
    final withTafsir = verses.where((v) => v.tafsirs.isNotEmpty).toList();
    for (final v in withTafsir) {
      out.writeln();
      if (verses.length > 1) {
        out.writeln(AppLanguage.l10n.verseHeading(AppDigits.of(v.ayah.number)));
      }
      for (final t in v.tafsirs) {
        out.writeln('${t.book}:');
        out.writeln(t.text);
        out.writeln();
      }
    }
    if (signature) {
      out.writeln();
      out.write(AppLanguage.l10n.shareSignature(AppConstants.appName));
    }
    return out.toString().trim();
  }

  /// Splits the content into images no taller than a phone screen (about
  /// 9:19), so a whole Mushaf page, or the longest verse, fits in one and
  /// none is a long strip. Each part's height is worked out in the card's
  /// own logical pixels (see MushafShareCard): verses by their words and
  /// lines in the page glyphs, a tafsir by its lines. Verses are packed
  /// together while they fit and never split; a long tafsir is cut at the
  /// end of a sentence and continues on the next image. [fontSize] is the
  /// verse size chosen in the studio.
  List<MushafShareContent> imageParts({required double fontSize}) {
    // The card: 400 wide, 22 on each side, at most a phone screen tall,
    // less what every image has (paddings, banner, signature, part number).
    const width = 400.0;
    const textWidth = width - 44;
    const maxHeight = width * 19 / 9;
    const fixed = 20 + 14 + 40 + 10 + 14 + 45 + 16;
    const budget = maxHeight - fixed;

    // Verses: page glyphs at 0.88 of the size, lines 1.9 high. A Mushaf
    // line is 17 sizes wide and holds about 8.5 words: 2 sizes a word
    // (its number counts as one more).
    final glyph = fontSize * 0.88;
    final wordsPerLine = math.max(1, (textWidth / (glyph * 2)).floor());
    final verseLine = glyph * 1.9;
    int wordsOf(MushafAyah a) =>
        a.text.split(' ').where((w) => w.trim().isNotEmpty).length + 1;
    double versesHeight(int words) =>
        words == 0 ? 0 : (words / wordsPerLine).ceil() * verseLine;

    // Tafsir: 0.62 of the size, lines 1.8 high, in a box (12 padding, a
    // title line, 12 above it).
    final tafsirSize = fontSize * 0.62;
    final charsPerLine = math.max(
      10,
      ((textWidth - 24) / (tafsirSize * 0.48)).floor(),
    );
    final tafsirLine = tafsirSize * 1.8;
    const tafsirBox = 12 + 24 + 20 + 4;
    double tafsirHeight(String t) =>
        tafsirBox + (t.length / charsPerLine).ceil() * tafsirLine;
    // Characters that fit in [room] pixels of a new tafsir box.
    int charsIn(double room) =>
        ((room - tafsirBox) / tafsirLine).floor() * charsPerLine;

    final parts = <MushafShareContent>[];
    var verses = <MushafShareVerse>[];
    var words = 0;
    var tafsirs = 0.0;

    double used() => versesHeight(words) + tafsirs;

    void flush() {
      if (verses.isNotEmpty) parts.add(MushafShareContent(verses));
      verses = [];
      words = 0;
      tafsirs = 0;
    }

    for (final v in this.verses) {
      // The next verse with what is here already: too tall, a new image.
      if (verses.isNotEmpty &&
          versesHeight(words + wordsOf(v.ayah)) + tafsirs > budget) {
        flush();
      }
      var current = MushafShareVerse(v.ayah, const []);
      words += wordsOf(v.ayah);

      for (final t in v.tafsirs) {
        var rest = t.text;
        var continued = false;
        while (rest.isNotEmpty) {
          final room = budget - used();
          final fits = charsIn(room);
          if (tafsirHeight(rest) <= room) {
            current = MushafShareVerse(current.ayah, [
              ...current.tafsirs,
              MushafShareTafsir(t.book, rest, continued: continued),
            ], showAyah: current.showAyah);
            tafsirs += tafsirHeight(rest);
            rest = '';
          } else if (fits >= 160) {
            final cut = _cutAt(rest, fits);
            current = MushafShareVerse(current.ayah, [
              ...current.tafsirs,
              MushafShareTafsir(
                t.book,
                rest.substring(0, cut).trim(),
                continued: continued,
              ),
            ], showAyah: current.showAyah);
            rest = rest.substring(cut).trim();
            continued = true;
            verses.add(current);
            flush();
            current = MushafShareVerse(v.ayah, const [], showAyah: false);
          } else {
            // Too little room left here: move on to a fresh image.
            if (current.showAyah || current.tafsirs.isNotEmpty) {
              verses.add(current);
            }
            flush();
            current = MushafShareVerse(v.ayah, const [], showAyah: false);
          }
        }
      }
      verses.add(current);
    }
    flush();
    return parts;
  }

  /// Index to cut [text] at, at most [max]: the end of the last sentence or
  /// paragraph before it, else the last space.
  static int _cutAt(String text, int max) {
    if (text.length <= max) return text.length;
    final head = text.substring(0, max);
    for (final mark in ['\n', '.', '؟', '!', '؛', '،']) {
      final i = head.lastIndexOf(mark);
      if (i > max * 0.5) return i + 1;
    }
    final space = head.lastIndexOf(' ');
    return space > 0 ? space : max;
  }
}
