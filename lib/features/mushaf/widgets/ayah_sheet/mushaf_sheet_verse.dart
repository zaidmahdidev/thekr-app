import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_word_provider.dart';

/// The verse in the Mushaf glyphs, each word a target: tapping one selects it
/// (it lifts on a soft pill) and the word panel below shows it.
class MushafSheetVerse extends ConsumerWidget {
  const MushafSheetVerse({
    super.key,
    required this.ayah,
    required this.palette,
    required this.selectedWord,
    required this.onWord,
  });

  final MushafAyah ayah;
  final MushafPalette palette;

  /// Number of the selected word, or null.
  final int? selectedWord;
  final ValueChanged<MushafWord> onWord;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = ref.watch(mushafSheetWordsProvider(ayah));
    final tajweed = ref.watch(mushafSettingsProvider.select((s) => s.tajweed));

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.insets.sm,
        vertical: context.insets.md,
      ),
      decoration: BoxDecoration(
        color: palette.page,
        borderRadius: BorderRadius.circular(context.corners.lg),
        border: Border.all(color: palette.frame.withValues(alpha: 0.18)),
      ),
      child: words.when(
        loading: () => SizedBox(
          height: 60.h,
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: palette.brand,
            ),
          ),
        ),
        error: (_, _) => _Plain(ayah: ayah, palette: palette),
        data: (list) => list.isEmpty
            ? _Plain(ayah: ayah, palette: palette)
            : Wrap(
                textDirection: TextDirection.rtl,
                alignment: WrapAlignment.center,
                runSpacing: 2.h,
                children: [
                  for (final w in list)
                    _Word(
                      word: w.word,
                      fontFamily: MushafEngine.fontFamily(
                        w.page,
                        dark: palette.isDark,
                        tajweed: tajweed,
                      ),
                      palette: palette,
                      selected: w.word.number == selectedWord,
                      onTap: () {
                        onWord(w.word);
                      },
                    ),
                ],
              ),
      ),
    );
  }
}

class _Word extends StatelessWidget {
  const _Word({
    required this.word,
    required this.fontFamily,
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final MushafWord word;
  final String fontFamily;
  final MushafPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        decoration: BoxDecoration(
          color: selected ? palette.selection : Colors.transparent,
          borderRadius: BorderRadius.circular(context.corners.md),
        ),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: word.glyphs),
              if (word.isAyahEnd)
                TextSpan(
                  text: MushafAssets.ayahNumberGlyphs(word.ayah),
                  style: TextStyle(
                    fontFamily: MushafAssets.ayahNumberFont,
                    package: MushafAssets.package,
                    fontSize: 30.sp,
                    color: palette.brand,
                  ),
                ),
            ],
          ),
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 28.sp,
            height: 1.9,
            color: palette.ink,
          ),
        ),
      ),
    );
  }
}

/// Fallback when the page glyphs are not ready: the verse in the Hafs font.
class _Plain extends StatelessWidget {
  const _Plain({required this.ayah, required this.palette});

  final MushafAyah ayah;
  final MushafPalette palette;

  @override
  Widget build(BuildContext context) {
    return Text(
      ayah.text,
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      style: TextStyle(
        fontFamily: MushafAssets.hafsFont,
        package: MushafAssets.package,
        fontSize: 24.sp,
        height: 2,
        color: palette.ink,
      ),
    );
  }
}
