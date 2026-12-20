import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_word_provider.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_mistake.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_mistakes_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/mistakes/mushaf_pencil.dart';

/// A verse exactly as on the Mushaf page: the page's own glyphs, coloured
/// by tajweed when it is on, with its number in the verse circle. Used
/// wherever a verse is read outside the page (tafsir, list mode, the
/// selection), so it never looks different from the Mushaf.
///
/// Until the page font is ready, the verse shows in the Hafs font at the
/// same size, so nothing jumps around.
class MushafVerseText extends ConsumerWidget {
  const MushafVerseText({
    super.key,
    required this.ayah,
    required this.palette,
    required this.fontSize,
    this.alignment = WrapAlignment.center,
    this.height = 1.9,
    this.alwaysShowMistakes = false,
  });

  /// Shows the pencil marks even while they are hidden on the pages (the
  /// list of mistakes).
  final bool alwaysShowMistakes;

  final MushafAyah ayah;
  final MushafPalette palette;

  /// Size of the Mushaf glyphs, which draw larger than Hafs at the same size
  /// (the Hafs fallback is drawn larger, to take the same room).
  final double fontSize;
  final WrapAlignment alignment;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = ref.watch(mushafSheetWordsProvider(ayah));
    final tajweed = ref.watch(mushafSettingsProvider.select((s) => s.tajweed));
    final mistakes = ref.watch(
      alwaysShowMistakes
          ? mushafMistakesProvider
          : mushafVisibleMistakesProvider,
    );
    final pencil = palette.ink.withValues(alpha: 0.55);
    final list = words.valueOrNull;
    if (list == null || list.isEmpty) return _plain();

    final number = TextStyle(
      fontFamily: MushafAssets.ayahNumberFont,
      package: MushafAssets.package,
      fontSize: fontSize * 1.08,
      height: 1.5,
      color: palette.brand,
    );
    return Wrap(
      textDirection: TextDirection.rtl,
      alignment: alignment,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final w in list)
          if (mistakes[MushafMistake.keyOf(w.word.ayahUq, w.word.number)]
              case final m?)
            // A marked word: its letters carry the pencil mark, the verse
            // number after it not.
            Row(
              mainAxisSize: MainAxisSize.min,
              textDirection: TextDirection.rtl,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                MushafPencilMark(
                  mistake: m,
                  color: pencil,
                  child: Text(
                    w.word.glyphs,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: MushafEngine.fontFamily(
                        w.page,
                        dark: palette.isDark,
                        tajweed: tajweed,
                      ),
                      fontSize: fontSize,
                      height: height,
                      color: palette.ink,
                    ),
                  ),
                ),
                if (w.word.isAyahEnd)
                  Text(
                    MushafAssets.ayahNumberGlyphs(w.word.ayah),
                    style: number,
                  ),
              ],
            )
          else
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
                fontSize: fontSize,
                height: height,
                color: palette.ink,
              ),
            ),
      ],
    );
  }

  Widget _plain() {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '${ayah.text} '),
          TextSpan(
            text: MushafAssets.ayahNumberGlyphs(ayah.number),
            style: TextStyle(
              fontFamily: MushafAssets.ayahNumberFont,
              package: MushafAssets.package,
              color: palette.brand,
            ),
          ),
        ],
      ),
      textAlign: switch (alignment) {
        WrapAlignment.start => TextAlign.start,
        WrapAlignment.end => TextAlign.end,
        _ => TextAlign.center,
      },
      textDirection: TextDirection.rtl,
      style: TextStyle(
        fontFamily: MushafAssets.hafsFont,
        package: MushafAssets.package,
        fontSize: fontSize / 0.85,
        height: height,
        color: palette.ink,
      ),
    );
  }
}
