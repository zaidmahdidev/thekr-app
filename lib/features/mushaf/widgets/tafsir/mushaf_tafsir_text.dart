import 'package:flutter/material.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tafsir_quotes.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// A tafsir's text with the Quran it quotes set apart: in the reading
/// theme's colour, between the Mushaf's ornate brackets ﴿ ﴾ instead of the
/// books' plain `{ }`.
class MushafTafsirText extends StatelessWidget {
  const MushafTafsirText({
    super.key,
    required this.text,
    required this.palette,
    required this.style,
    this.selectable = false,
    this.maxLines,
  });

  final String text;
  final MushafPalette palette;
  final TextStyle? style;

  /// Text that can be selected and copied (the tafsir screen).
  final bool selectable;

  /// Folded: at most this many lines, ending in an ellipsis.
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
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
            TextSpan(text: run.text),
      ],
    );

    if (selectable) {
      return SelectableText.rich(
        span,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.justify,
      );
    }
    return Text.rich(
      span,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.justify,
    );
  }
}
