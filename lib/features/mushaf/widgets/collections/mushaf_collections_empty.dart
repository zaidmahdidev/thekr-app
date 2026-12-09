import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_collection.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_bookmark_glyph.dart';

/// Shown while the user has no collection: what collections are for, with a
/// one-tap "create".
class MushafCollectionsEmpty extends StatelessWidget {
  const MushafCollectionsEmpty({
    super.key,
    required this.palette,
    required this.onCreate,
  });

  final MushafPalette palette;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.xl);
    return Container(
      padding: EdgeInsets.all(context.insets.md),
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            palette.brand.withValues(alpha: 0.12),
            palette.accent.withValues(alpha: 0.10),
          ],
        ),
        border: Border.all(color: palette.brand.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: [
          // A fan of the five colours: a hint of what is possible.
          SizedBox(
            height: 40.sp,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final c in MushafCollectionColors.all)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3.w),
                    child: MushafBookmarkGlyph(color: c.color, size: 30.sp),
                  ),
              ],
            ),
          ),
          SizedBox(height: context.insets.sm),
          Text(
            'صنّف آياتك',
            style: context.textStyles.titleMedium?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'اجمع آيات للتدبر أو الحفظ، أو ضع علامة «وصلت هنا» تنتقل معك. '
            'كل تصنيف يلوّن آياته في الصفحة.',
            textAlign: TextAlign.center,
            style: context.textStyles.bodySmall?.copyWith(
              color: palette.inkMuted,
              height: 1.6,
            ),
          ),
          SizedBox(height: context.insets.md),
          FilledButton.icon(
            onPressed: onCreate,
            style: FilledButton.styleFrom(
              backgroundColor: palette.brand,
              foregroundColor: palette.onBrand,
              padding: EdgeInsets.symmetric(
                horizontal: context.insets.lg,
                vertical: 12.h,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.corners.lg),
              ),
            ),
            icon: AppIcon(
              HugeIcons.strokeRoundedBookmarkAdd02,
              size: 18.sp,
              color: palette.onBrand,
            ),
            label: Text(
              'إنشاء تصنيف',
              style: context.textStyles.titleSmall?.copyWith(
                color: palette.onBrand,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
