import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// A choice in the tasmee sheets (a mode, an engine): icon, title and a
/// line of explanation; the chosen one is outlined in the brand colour
/// with a tick.
class MushafTasmeeOptionCard extends StatelessWidget {
  const MushafTasmeeOptionCard({
    super.key,
    required this.palette,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final MushafPalette palette;
  final AppIconData icon;
  final String title;
  final String subtitle;
  final bool selected;

  /// Null while the choice cannot change.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.lg);
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: onTap == null && !selected ? 0.5 : 1,
      child: Material(
        color: selected ? palette.brand.withValues(alpha: 0.1) : palette.card,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(
              horizontal: context.insets.md,
              vertical: 10.h,
            ),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected
                    ? palette.brand.withValues(alpha: 0.7)
                    : palette.card,
                width: 1.4,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 38.w,
                  height: 38.w,
                  decoration: BoxDecoration(
                    color: selected
                        ? palette.brand
                        : palette.brand.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: AppIcon(
                      icon,
                      size: 20.sp,
                      color: selected ? palette.onBrand : palette.brand,
                    ),
                  ),
                ),
                SizedBox(width: context.insets.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: context.textStyles.titleSmall?.copyWith(
                          color: palette.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: context.textStyles.labelSmall?.copyWith(
                          color: palette.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedScale(
                  duration: const Duration(milliseconds: 200),
                  scale: selected ? 1 : 0,
                  child: AppIcon(
                    HugeIcons.strokeRoundedCheckmarkCircle02,
                    size: 22.sp,
                    color: palette.brand,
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
