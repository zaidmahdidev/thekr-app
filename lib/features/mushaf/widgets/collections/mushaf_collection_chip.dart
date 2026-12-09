import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_bookmark_glyph.dart';

/// A collection pill: its bookmark and name, filled with the collection
/// colour when [active].
class MushafCollectionChip extends StatelessWidget {
  const MushafCollectionChip({
    super.key,
    required this.name,
    required this.color,
    required this.active,
    required this.palette,
    this.onTap,
  });

  final String name;
  final Color color;
  final bool active;
  final MushafPalette palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.xl);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
          decoration: BoxDecoration(
            color: active ? color : color.withValues(alpha: 0.08),
            borderRadius: radius,
            border: Border.all(
              color: active ? color : color.withValues(alpha: 0.45),
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.32),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                // A small bounce each time the state flips.
                key: ValueKey(active),
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                builder: (_, s, child) =>
                    Transform.scale(scale: s, child: child),
                child: MushafBookmarkGlyph(
                  color: active ? palette.onBrand : color,
                  size: 15.sp,
                  filled: active,
                ),
              ),
              SizedBox(width: 6.w),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 140.w),
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: (context.textStyles.labelLarge ?? const TextStyle())
                      .copyWith(
                        color: active ? palette.onBrand : palette.ink,
                        fontWeight: FontWeight.w700,
                      ),
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
