import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// What shows under a card being swiped away: a soft red strip with the
/// delete icon at the end the card leaves from.
class MushafSwipeBackground extends StatelessWidget {
  const MushafSwipeBackground({
    super.key,
    required this.label,
    required this.palette,
  });

  final String label;
  final MushafPalette palette;

  @override
  Widget build(BuildContext context) {
    final danger = context.colors.error;
    return Container(
      alignment: AlignmentDirectional.centerEnd,
      padding: EdgeInsets.symmetric(horizontal: context.insets.lg),
      decoration: BoxDecoration(
        color: danger.withValues(alpha: palette.isDark ? 0.3 : 0.14),
        borderRadius: BorderRadius.circular(context.corners.lg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(HugeIcons.strokeRoundedDelete02, size: 20.sp, color: danger),
          SizedBox(width: 6.w),
          Text(
            label,
            style: context.textStyles.labelLarge?.copyWith(
              color: danger,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
