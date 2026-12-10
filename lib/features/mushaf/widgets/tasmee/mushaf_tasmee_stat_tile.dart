import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// One count of the tasmee result (words right, mistakes…).
class MushafTasmeeStatTile extends StatelessWidget {
  const MushafTasmeeStatTile({
    super.key,
    required this.palette,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final MushafPalette palette;
  final AppIconData icon;
  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.insets.sm,
        vertical: 10.h,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(context.corners.lg),
      ),
      child: Column(
        children: [
          AppIcon(icon, size: 20.sp, color: color),
          SizedBox(height: 4.h),
          Text(
            AppDigits.of(value),
            style: context.textStyles.titleLarge?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.labelSmall?.copyWith(
              color: palette.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
