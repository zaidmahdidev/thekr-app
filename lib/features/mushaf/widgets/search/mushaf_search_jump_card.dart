import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/quran_text.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_search_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// «انتقل إلى …»: shown when the query names a verse directly ("2:255",
/// "البقرة 255"), so one tap lands on it.
class MushafSearchJumpCard extends StatelessWidget {
  const MushafSearchJumpCard({
    super.key,
    required this.ayah,
    required this.palette,
    required this.onTap,
  });

  final MushafAyah ayah;
  final MushafPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final surah = MushafEngine.surah(ayah.surah);
    final title = surah == null ? '' : MushafSearchText.surahTitle(surah);
    final radius = BorderRadius.circular(context.corners.lg);

    return Material(
      color: palette.brand.withValues(alpha: 0.1),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.all(context.insets.md - 4.w),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: palette.brand.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(
                  color: palette.brand,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: AppIcon(
                    HugeIcons.strokeRoundedSent,
                    size: 18.sp,
                    color: palette.onBrand,
                  ),
                ),
              ),
              SizedBox(width: context.insets.sm + 4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.goToVerse(title, QuranText.digits(ayah.number)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleSmall?.copyWith(
                        color: palette.brand,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      MushafSearchText.firstWords(ayah.text, 8),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: MushafAssets.hafsFont,
                        package: MushafAssets.package,
                        fontSize: 16.sp,
                        height: 1.5,
                        color: palette.ink,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: context.insets.sm),
              Text(
                context.l10n.pageShort(QuranText.digits(ayah.page)),
                style: context.textStyles.labelSmall?.copyWith(
                  color: palette.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
