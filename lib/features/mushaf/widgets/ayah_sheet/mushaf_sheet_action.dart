import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// A round icon with a label under it, for the verse sheet's action row.
class MushafSheetAction extends StatelessWidget {
  const MushafSheetAction({
    super.key,
    required this.palette,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final MushafPalette palette;
  final AppIconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(context.corners.lg),
      onTap: () {
        onTap();
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 6.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46.w,
              height: 46.w,
              decoration: BoxDecoration(
                color: palette.brand.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: AppIcon(icon, size: 21.sp, color: palette.brand),
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              style: context.textStyles.labelMedium?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
