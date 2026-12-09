import 'package:flutter/material.dart';
import 'package:thekr_app/core/widgets/share_card_signature.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/share/mushaf_share_content.dart';

/// Logical width of a shared image (rendered at 3x: 1200 px).
const double kMushafShareWidth = 400;

/// The image that is shared: the surah name in calligraphy, the verses in
/// the Uthmani script, the chosen tafsirs, the reference and the signature.
///
/// Sizes are fixed logical pixels (not screen-relative), so every image looks
/// the same whatever phone made it.
class MushafShareCard extends StatelessWidget {
  const MushafShareCard({
    super.key,
    required this.content,
    required this.palette,
    required this.fontSize,
    required this.signature,
    this.part,
  });

  final MushafShareContent content;
  final MushafPalette palette;

  /// Size of the verse text; the tafsir follows it.
  final double fontSize;
  final bool signature;

  /// "1/3" when the share was split into several images.
  final String? part;

  @override
  Widget build(BuildContext context) {
    final first = content.verses.first.ayah;
    final sameSurah = content.verses.every((v) => v.ayah.surah == first.surah);
    final shown = content.verses.where((v) => v.showAyah).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: kMushafShareWidth,
        color: palette.page,
        padding: const EdgeInsets.all(14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: palette.frame.withValues(alpha: 0.45),
              width: 1.2,
            ),
          ),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (sameSurah && shown.isNotEmpty)
                Text(
                  '${first.surah}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: MushafAssets.surahNameFont,
                    package: MushafAssets.package,
                    fontSize: 44,
                    height: 1.3,
                    color: palette.brand,
                  ),
                ),
              if (shown.isEmpty)
                Text(
                  'تابع التفسير · ${content.reference}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: palette.frame,
                  ),
                ),
              if (shown.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    children: [
                      for (final v in shown) ...[
                        TextSpan(text: '${v.ayah.text} '),
                        TextSpan(
                          text: MushafAssets.ayahNumberGlyphs(v.ayah.number),
                          style: TextStyle(
                            fontFamily: MushafAssets.ayahNumberFont,
                            package: MushafAssets.package,
                            color: palette.brand,
                          ),
                        ),
                        const TextSpan(text: ' '),
                      ],
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: MushafAssets.hafsFont,
                    package: MushafAssets.package,
                    fontSize: fontSize,
                    height: 2,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content.reference,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: palette.frame,
                  ),
                ),
              ],
              for (final v in content.verses)
                if (v.tafsirs.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _TafsirBlock(
                    verse: v,
                    palette: palette,
                    showNumber: content.verses.length > 1,
                    fontSize: fontSize * 0.62,
                  ),
                ],
              const SizedBox(height: 12),
              // The same watermark as every image the app shares.
              if (signature) ShareCardSignature(color: palette.ink),
              if (part != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    part!,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10, color: palette.inkMuted),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TafsirBlock extends StatelessWidget {
  const _TafsirBlock({
    required this.verse,
    required this.palette,
    required this.showNumber,
    required this.fontSize,
  });

  final MushafShareVerse verse;
  final MushafPalette palette;
  final bool showNumber;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < verse.tafsirs.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Text(
              [
                verse.tafsirs[i].book,
                if (showNumber) 'الآية ${verse.ayah.number}',
                if (verse.tafsirs[i].continued) 'تابع',
              ].join(' · '),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: palette.brand,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              verse.tafsirs[i].text,
              textAlign: TextAlign.justify,
              style: TextStyle(
                fontSize: fontSize,
                height: 1.8,
                color: palette.ink,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
