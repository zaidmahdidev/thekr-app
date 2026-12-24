import 'package:flutter/material.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tafsir_quotes.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// A tafsir's text with the Quran it quotes set apart: in the reading
/// theme's colour, between the Mushaf's ornate brackets ﴿ ﴾ instead of the
/// books' plain `{ }`. A book of word meanings shows each word it explains
/// in the theme's colour before its meaning; with [hadith], the Prophet's
/// words quoted between « » are set apart too.
class MushafTafsirText extends StatelessWidget {
  const MushafTafsirText({
    super.key,
    required this.text,
    required this.palette,
    required this.style,
    this.selectable = false,
    this.maxLines,
    this.wordMeanings = false,
    this.hadith = false,
    this.hideChains = false,
  });

  /// Leaves out the lines that are only a chain of narrators («أخبرنا
  /// فلان… قال:»), keeping every word of what is narrated.
  final bool hideChains;

  /// A line that is only a chain: it starts as one and ends with «:», the
  /// narration following on its own line.
  /// Who told it, from a chain: its last link («عن ابن عباس، أنه قال:»).
  /// Null when there is no short one.
  static String? _teller(String chain) {
    final at = chain.lastIndexOf('عن ');
    if (at < 0) return null;
    final last = chain.substring(at).trim();
    return last.length <= 60 ? last : null;
  }

  static final RegExp _chain = RegExp(
    r'^(و|ف)?(أخبر|حدث|حدّث|حدَّث|أنبأ)[^\n]*:\s*$',
  );

  /// Lines of «word: meaning» (as-Siraj): the word stands out.
  final bool wordMeanings;

  /// Hadith quoted between « » stand out (the surah information).
  final bool hadith;

  final String text;
  final MushafPalette palette;
  final TextStyle? style;

  /// Text that can be selected and copied (the tafsir screen).
  final bool selectable;

  /// Folded: at most this many lines, ending in an ellipsis.
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    // A chain gives way to its last link, so the narration keeps who told
    // it.
    final text = hideChains
        ? [
            for (final line in this.text.split('\n'))
              if (!_chain.hasMatch(line.trim()))
                line
              else if (_teller(line) case final teller?)
                teller,
          ].join('\n')
        : this.text;
    final quran = style?.copyWith(
      color: palette.brand,
      fontWeight: FontWeight.w600,
    );
    final bracket = quran?.copyWith(
      fontFamily: MushafAssets.hafsFont,
      package: MushafAssets.package,
      fontWeight: FontWeight.normal,
      color: palette.accent,
    );
    final span = TextSpan(
      style: style,
      children: [
        for (final run in MushafTafsirQuotes.split(text))
          if (run.quran) ...[
            TextSpan(text: '﴿', style: bracket),
            TextSpan(text: run.text, style: quran),
            TextSpan(text: '﴾', style: bracket),
          ] else
            ..._plain(run.text),
      ],
    );

    // Word meanings are short lines: they keep to the right edge.
    final align = wordMeanings ? TextAlign.start : TextAlign.justify;
    if (selectable) {
      return SelectableText.rich(
        span,
        textDirection: TextDirection.rtl,
        textAlign: align,
      );
    }
    return Text.rich(
      span,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      textDirection: TextDirection.rtl,
      textAlign: align,
    );
  }

  /// Text outside the Quran quotes: the explained word of each line, or
  /// the hadith, set apart when asked.
  List<InlineSpan> _plain(String text) {
    if (wordMeanings) {
      final word = style?.copyWith(
        color: palette.brand,
        fontWeight: FontWeight.w700,
      );
      final spans = <InlineSpan>[];
      final lines = text.split('\n');
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        final colon = line.indexOf(':');
        if (colon > 0 && colon < 60) {
          spans
            ..add(TextSpan(text: line.substring(0, colon), style: word))
            ..add(TextSpan(text: line.substring(colon)));
        } else {
          spans.add(TextSpan(text: line));
        }
        if (i < lines.length - 1) spans.add(const TextSpan(text: '\n'));
      }
      return spans;
    }
    if (hadith) {
      final quoted = style?.copyWith(color: palette.accent);
      final spans = <InlineSpan>[];
      var at = 0;
      for (final m in RegExp('«[^»]*»').allMatches(text)) {
        if (m.start > at)
          spans.add(TextSpan(text: text.substring(at, m.start)));
        spans.add(TextSpan(text: m.group(0), style: quoted));
        at = m.end;
      }
      if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
      return spans;
    }
    return [TextSpan(text: text)];
  }
}
