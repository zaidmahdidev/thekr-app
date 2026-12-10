import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// A card of the drawer's horizontal row ("آخر قراءة", "الملاحظات", or one
/// collection). The selected card lifts and takes its colour.
class MushafDrawerTabCard extends StatelessWidget {
  const MushafDrawerTabCard({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final Color color;
  final bool selected;
  final MushafPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.lg);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: 108.w,
      margin: EdgeInsetsDirectional.only(
        end: context.insets.sm,
        top: selected ? 0 : 3.h,
        bottom: selected ? 3.h : 0,
      ),
      decoration: BoxDecoration(
        color: selected ? color.withValues(alpha: 0.14) : palette.card,
        borderRadius: radius,
        border: Border.all(
          color: selected ? color : palette.ink.withValues(alpha: 0.05),
          width: selected ? 1.5 : 1,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: () {
            onTap();
          },
          child: Padding(
            padding: EdgeInsets.all(8.w),
            // Scales down rather than overflowing when the system font is
            // large or the Arabic line height is taller than expected.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.topStart,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  leading,
                  SizedBox(height: 6.h),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.labelLarge?.copyWith(
                          color: palette.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.labelSmall?.copyWith(
                          color: palette.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
