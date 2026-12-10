import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// Says a commentary covers several verses together («تفسير الآيات ٢–٣
/// معًا»), so the same text under the next verse reads as the book's way,
/// not a fault.
class MushafTafsirSpanChip extends StatelessWidget {
  const MushafTafsirSpanChip({
    super.key,
    required this.palette,
    required this.label,
  });

  final MushafPalette palette;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: palette.brand.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(context.corners.xl),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(
            HugeIcons.strokeRoundedLink01,
            size: 14.sp,
            color: palette.brand,
          ),
          SizedBox(width: 6.w),
          Text(
            label,
            style: context.textStyles.labelMedium?.copyWith(
              color: palette.brand,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
