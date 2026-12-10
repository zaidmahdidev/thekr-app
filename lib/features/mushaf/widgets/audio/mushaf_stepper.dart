import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// A labelled − value + control, for repeat counts.
class MushafStepper extends StatelessWidget {
  const MushafStepper({
    super.key,
    required this.palette,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
  });

  final MushafPalette palette;
  final String title;
  final int value;
  final int min;
  final int max;
  final String Function(int value) format;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget round(AppIconData icon, bool enabled, int to) {
      return InkResponse(
        onTap: enabled
            ? () {
                onChanged(to);
              }
            : null,
        radius: 22.r,
        child: Container(
          width: 34.w,
          height: 34.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: palette.brand.withValues(alpha: enabled ? 0.14 : 0.05),
          ),
          child: AppIcon(
            icon,
            size: 18.sp,
            color: enabled ? palette.brand : palette.inkMuted,
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.insets.md,
        vertical: 8.h,
      ),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: context.textStyles.titleSmall?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          round(HugeIcons.strokeRoundedMinusSign, value > min, value - 1),
          SizedBox(
            width: 84.w,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              child: Text(
                format(value),
                key: ValueKey(value),
                textAlign: TextAlign.center,
                style: context.textStyles.labelLarge?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          round(HugeIcons.strokeRoundedPlusSign, value < max, value + 1),
        ],
      ),
    );
  }
}
