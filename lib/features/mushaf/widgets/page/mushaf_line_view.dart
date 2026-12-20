import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tasmee_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_collections_provider.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_mistake.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_mistakes_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_highlight_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tasmee_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_highlight_paragraph.dart';

/// Font size the page is laid out at before it is scaled to the screen. Only
/// the proportions matter: the whole page is fitted to the available space.
const double kMushafBaseFontSize = 40;

/// Line height of the Mushaf text, as a multiple of the font size.
const double kMushafLineHeight = 1.9;

/// One printed line of a Mushaf page.
///
/// It rebuilds only when the highlights of its own verses change. Touches are
/// handled by the page (so a drag can run across lines); the page finds the
/// word under a finger with [wordAt].
class MushafLineView extends ConsumerWidget {
  const MushafLineView({
    super.key,
    required this.line,
    required this.fontFamily,
    required this.palette,
    required this.paragraphKey,
    required this.page,
  });

  /// Page the line belongs to (recitation testing works on one page).
  final int page;

  final MushafLine line;
  final String fontFamily;
  final MushafPalette palette;

  /// Key on the inner [RichText], so the page can reach its render object.
  final GlobalKey paragraphKey;

  /// Characters a word takes in the line: its glyphs, plus the verse number
  /// after the last word of a verse.
  static int _length(MushafWord w) =>
      w.glyphs.length +
      (w.isAyahEnd ? MushafAssets.ayahNumberGlyphs(w.ayah).length : 0);

  /// Character range [start, end) of each word of [line], in order. The verse
  /// number belongs to the last word, so selecting a verse covers its number.
  static List<(int, int)> wordRanges(MushafLine line) {
    final ranges = <(int, int)>[];
    var offset = 0;
    for (final w in line.words) {
      ranges.add((offset, offset + _length(w)));
      offset += _length(w);
    }
    return ranges;
  }

  /// The word of [line] at character [offset], or the nearest one.
  static MushafWord? wordAt(MushafLine line, int offset) {
    if (line.words.isEmpty) return null;
    final ranges = wordRanges(line);
    for (var i = 0; i < ranges.length; i++) {
      if (offset < ranges[i].$2) return line.words[i];
    }
    return line.words.last;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ayahs = {for (final w in line.words) w.ayahUq};
    final layers = ref.watch(
      mushafHighlightProvider.select((h) => h.layersFor(ayahs)),
    );
    // Rebuilds with every word the tasmee engine marks, on its page only.
    final tasmee = ref.watch(
      mushafTasmeeProvider.select(
        (t) => t.active && t.page == page ? t.revision : -1,
      ),
    );
    final testing = tasmee >= 0;
    // Verses ending on this line that have a note (a string, so the line
    // rebuilds only when that set changes).
    final noted = ref.watch(
      mushafNotesProvider.select(
        (notes) => [
          for (final w in line.words)
            if (w.isAyahEnd && notes.containsKey(w.ayahUq)) w.ayahUq,
        ].join(','),
      ),
    );
    // Pencil marks on this line's words (a string, so the line rebuilds
    // only when they change).
    final marked = ref.watch(
      mushafVisibleMistakesProvider.select(
        (all) => [
          for (final w in line.words)
            if (all[MushafMistake.keyOf(w.ayahUq, w.number)] case final m?)
              '${m.key}/${m.kind.name}/${m.count}',
        ].join(','),
      ),
    );
    // Unsaid words are hidden with this page's own hidden font, once it is
    // loaded (each page has one).
    final hiddenReady =
        testing && (ref.watch(mushafHiddenFontProvider(page)).value ?? false);
    final hideUnsaid =
        testing && !MushafTasmeeEngine.showAllWords && hiddenReady;
    final statuses = testing
        ? [
            for (final w in line.words)
              MushafTasmeeEngine.statusOf(w.ayahUq, w.number),
          ]
        : const <MushafTasmeeWord?>[];

    final text = RichText(
      key: paragraphKey,
      textDirection: TextDirection.rtl,
      textAlign: line.centered ? TextAlign.center : TextAlign.justify,
      softWrap: false,
      text: TextSpan(
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: kMushafBaseFontSize,
          height: kMushafLineHeight,
          color: palette.ink,
        ),
        children: [
          for (var i = 0; i < line.words.length; i++) ...[
            TextSpan(
              text: line.words[i].glyphs,
              // A word not recited yet keeps its place but is not drawn.
              style: hideUnsaid && statuses[i] == MushafTasmeeWord.hidden
                  ? TextStyle(
                      fontFamily: MushafTasmeeEngine.hiddenFontFamily(page),
                    )
                  : null,
            ),
            if (line.words[i].isAyahEnd)
              TextSpan(
                text: MushafAssets.ayahNumberGlyphs(line.words[i].ayah),
                style: TextStyle(
                  fontFamily: MushafAssets.ayahNumberFont,
                  package: MushafAssets.package,
                  fontSize: kMushafBaseFontSize * 1.12,
                  height: 1.5,
                  color: palette.brand,
                ),
              ),
          ],
        ],
      ),
    );

    final runs = [
      ..._runs(layers),
      if (testing) ..._tasmeeRuns(statuses),
      if (noted.isNotEmpty) ..._noteRuns(noted),
      // Not during tasmee: they would tell where the words are, and where
      // the reciter went wrong before.
      if (marked.isNotEmpty && !testing)
        ..._pencilRuns(ref.read(mushafMistakesProvider)),
    ];
    if (runs.isEmpty) return text;
    return MushafHighlightParagraph(runs: runs, child: text);
  }

  /// A teacher's pencil mark on each word with a mistake (the word's
  /// letters only, not the verse number after it).
  List<MushafHighlightRun> _pencilRuns(Map<String, MushafMistake> all) {
    final ranges = wordRanges(line);
    final color = palette.ink.withValues(alpha: 0.55);
    return [
      for (var i = 0; i < line.words.length; i++)
        if (all[MushafMistake.keyOf(line.words[i].ayahUq, line.words[i].number)]
            case final m?)
          MushafHighlightRun(
            ranges[i].$1,
            ranges[i].$1 + line.words[i].glyphs.length,
            color,
            pencil: m,
          ),
    ];
  }

  /// A dot over the number of each verse that has a note.
  List<MushafHighlightRun> _noteRuns(String noted) {
    final uqs = noted.split(',').map(int.parse).toSet();
    final ranges = wordRanges(line);
    return [
      for (var i = 0; i < line.words.length; i++)
        if (line.words[i].isAyahEnd && uqs.contains(line.words[i].ayahUq))
          MushafHighlightRun(
            ranges[i].$2 -
                MushafAssets.ayahNumberGlyphs(line.words[i].ayah).length,
            ranges[i].$2,
            palette.accent,
            dot: true,
          ),
    ];
  }

  /// Recitation testing: the word being said, and each word said right or
  /// with a mistake.
  List<MushafHighlightRun> _tasmeeRuns(List<MushafTasmeeWord?> statuses) {
    final ranges = wordRanges(line);
    return [
      for (var i = 0; i < statuses.length; i++)
        if (switch (statuses[i]) {
              MushafTasmeeWord.current => palette.accent.withValues(alpha: 0.4),
              MushafTasmeeWord.correct => palette.correct,
              MushafTasmeeWord.incorrect => palette.mistake,
              _ => null,
            }
            case final color?)
          MushafHighlightRun(ranges[i].$1, ranges[i].$2, color),
    ];
  }

  /// Highlight runs for this line, bottom layer first.
  List<MushafHighlightRun> _runs(MushafLineLayers layers) {
    final ranges = wordRanges(line);

    // Character span of each verse on this line.
    final spans = <int, (int, int)>{};
    for (var i = 0; i < line.words.length; i++) {
      final uq = line.words[i].ayahUq;
      final r = ranges[i];
      final prev = spans[uq];
      spans[uq] = prev == null ? r : (prev.$1, r.$2);
    }

    MushafHighlightRun? runOf(int uq, Color color) {
      final s = spans[uq];
      return s == null ? null : MushafHighlightRun(s.$1, s.$2, color);
    }

    return [
      for (final e in layers.marks.entries)
        ?runOf(e.key, e.value.withValues(alpha: palette.isDark ? 0.35 : 0.3)),
      if (layers.playing != null) ?runOf(layers.playing!, palette.recitation),
      if (layers.pulse != null)
        ?runOf(layers.pulse!, palette.accent.withValues(alpha: 0.35)),
      for (final uq in layers.selected) ?runOf(uq, palette.selection),
    ];
  }
}
