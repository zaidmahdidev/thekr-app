import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/widgets/share_card_signature.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_word_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_word_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_line_view.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_surah_banner.dart';
import 'package:thekr_app/features/mushaf/widgets/share/mushaf_share_content.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Logical width of a shared image (rendered at 3x: 1200 px).
const double kMushafShareWidth = 400;

/// The image that is shared, as the Mushaf prints it: the surah's banner,
/// the verses in the page's own glyphs (with tajweed colours when they are
/// on), the reference, the chosen tafsirs and the signature. No frame: the
/// paper is the frame.
///
/// Its height follows the content, so even the longest verse (al-Baqarah
/// 282) fits whole. Sizes are fixed logical pixels and the text scale is
/// pinned to 1, so every image is the same whatever phone or font setting
/// made it.
class MushafShareCard extends ConsumerWidget {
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

  /// Glyph size for a chosen [fontSize]: the Mushaf glyphs draw larger than
  /// the Hafs font at the same size.
  static double glyphSize(double fontSize) => fontSize * 0.88;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tajweed = ref.watch(mushafSettingsProvider.select((s) => s.tajweed));
    final first = content.verses.first.ayah;
    final sameSurah = content.verses.every((v) => v.ayah.surah == first.surah);
    final shown = content.verses.where((v) => v.showAyah).toList();
    final reference = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: palette.frame,
    );

    // Every verse's words, once loaded (the studio loads them before it
    // captures). A verse not ready yet shows in the Hafs font.
    final words = <int, List<MushafSheetWord>>{
      for (final v in shown)
        v.ayah.uq:
            ref.watch(mushafSheetWordsProvider(v.ayah)).valueOrNull ??
            const <MushafSheetWord>[],
    };

    // Material: text drawn outside one gets Flutter's yellow warning
    // underline (the image is captured in the app's overlay).
    return Material(
      type: MaterialType.transparency,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            width: kMushafShareWidth,
            color: palette.page,
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (sameSurah && shown.isNotEmpty) ...[
                  // The page's banner, drawn at the page's width and scaled
                  // down, so it keeps the Mushaf's proportions.
                  FittedBox(
                    fit: BoxFit.fitWidth,
                    child: SizedBox(
                      width: kMushafBaseFontSize * 17,
                      child: MushafSurahBanner(
                        surah: first.surah,
                        palette: palette,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (shown.isEmpty)
                  Text(
                    context.l10n.tafsirContinues(content.reference),
                    textAlign: TextAlign.center,
                    style: reference,
                  ),
                if (shown.isNotEmpty) ...[
                  _Verses(
                    verses: [for (final v in shown) v.ayah],
                    words: words,
                    palette: palette,
                    tajweed: tajweed,
                    fontSize: fontSize,
                  ),
                  // The banner names the surah and each verse carries its
                  // number; the reference is needed only across surahs.
                  if (!sameSurah) ...[
                    const SizedBox(height: 6),
                    Text(
                      content.reference,
                      textAlign: TextAlign.center,
                      style: reference,
                    ),
                  ],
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
                const SizedBox(height: 14),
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
      ),
    );
  }
}

/// The verses flowing together, centred, word by word in the page fonts,
/// each followed by its number in the verse circle.
class _Verses extends StatelessWidget {
  const _Verses({
    required this.verses,
    required this.words,
    required this.palette,
    required this.tajweed,
    required this.fontSize,
  });

  final List<MushafAyah> verses;
  final Map<int, List<MushafSheetWord>> words;
  final MushafPalette palette;
  final bool tajweed;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final size = MushafShareCard.glyphSize(fontSize);
    final number = TextStyle(
      fontFamily: MushafAssets.ayahNumberFont,
      package: MushafAssets.package,
      fontSize: size * 1.08,
      color: palette.brand,
    );
    return Wrap(
      textDirection: TextDirection.rtl,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final a in verses)
          if ((words[a.uq] ?? const []).isEmpty)
            // Not loaded: the verse in the Hafs font, as one block.
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '${a.text} '),
                  TextSpan(
                    text: MushafAssets.ayahNumberGlyphs(a.number),
                    style: number,
                  ),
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
            )
          else
            for (final w in words[a.uq]!)
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: w.word.glyphs),
                    if (w.word.isAyahEnd)
                      TextSpan(
                        text: MushafAssets.ayahNumberGlyphs(w.word.ayah),
                        style: number,
                      ),
                  ],
                ),
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: MushafEngine.fontFamily(
                    w.page,
                    dark: palette.isDark,
                    tajweed: tajweed,
                  ),
                  fontSize: size,
                  height: 1.9,
                  color: palette.ink,
                ),
              ),
      ],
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
                if (showNumber) context.l10n.verseN(verse.ayah.number),
                if (verse.tafsirs[i].continued) context.l10n.shareContinued,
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
