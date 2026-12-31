import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/quran_text.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_search_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Surahs whose name fits the query, as a row of quick chips above the
/// verse results: one tap opens the surah.
class MushafSearchSurahChips extends StatelessWidget {
  const MushafSearchSurahChips({
    super.key,
    required this.surahs,
    required this.palette,
    required this.onSelect,
  });

  final List<MushafSurah> surahs;
  final MushafPalette palette;
  final ValueChanged<MushafSurah> onSelect;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.lg);
    return SizedBox(
      height: 54.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: context.insets.md),
        itemCount: surahs.length,
        separatorBuilder: (_, _) => SizedBox(width: context.insets.sm),
        itemBuilder: (context, i) {
          final s = surahs[i];
          return Semantics(
            button: true,
            label: context.l10n.surahTitle(MushafSearchText.surahTitle(s)),
            excludeSemantics: true,
            child: Material(
              color: palette.brand,
              borderRadius: radius,
              child: InkWell(
                onTap: () => onSelect(s),
                borderRadius: radius,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.insets.md),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${s.number}',
                        style: TextStyle(
                          fontFamily: MushafAssets.surahNameFont,
                          package: MushafAssets.package,
                          fontSize: 24.sp,
                          height: 1.2,
                          color: palette.onBrand,
                        ),
                      ),
                      SizedBox(width: context.insets.sm),
                      Text(
                        context.l10n.pageShort(QuranText.digits(s.startPage)),
                        style: context.textStyles.labelSmall?.copyWith(
                          color: palette.onBrand.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
