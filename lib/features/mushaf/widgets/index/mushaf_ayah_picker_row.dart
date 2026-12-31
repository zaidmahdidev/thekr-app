import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/quran_text.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_search_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_ayah_number_badge.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// One verse in the inline picker: number, opening words in the Quran font
/// and its page.
class MushafAyahPickerRow extends StatelessWidget {
  const MushafAyahPickerRow({
    super.key,
    required this.ayah,
    required this.palette,
    required this.onTap,
    this.selected = false,
    this.showSurah = false,
  });

  /// Names the verse's surah (in a list that runs across surahs) where the
  /// page would be.
  final bool showSurah;

  /// The verse already chosen (e.g. the one being recited).
  final bool selected;

  final MushafAyah ayah;
  final MushafPalette palette;
  final VoidCallback onTap;

  /// Fixed height, so the picker can size itself and use `itemExtent`.
  static double get extent => 50.h;

  @override
  Widget build(BuildContext context) {
    // Its own Material, so the mark shows above the panel's fill.
    return Material(
      color: selected
          ? palette.brand.withValues(alpha: 0.14)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(context.corners.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.corners.md),
        child: SizedBox(
          height: extent,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.insets.sm),
            child: Row(
              children: [
                MushafAyahNumberBadge(number: ayah.number, palette: palette),
                SizedBox(width: context.insets.sm),
                Expanded(
                  child: Text(
                    MushafSearchText.firstWords(ayah.text, 9),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: MushafAssets.hafsFont,
                      package: MushafAssets.package,
                      fontSize: 17.sp,
                      height: 1.5,
                      color: palette.ink,
                    ),
                  ),
                ),
                SizedBox(width: context.insets.sm),
                Text(
                  showSurah
                      ? MushafEngine.surah(ayah.surah)?.displayName ?? ''
                      : context.l10n.pageShort(QuranText.digits(ayah.page)),
                  style: context.textStyles.labelSmall?.copyWith(
                    color: palette.inkMuted,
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
