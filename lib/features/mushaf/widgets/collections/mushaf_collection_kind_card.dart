import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_collection.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// One of the two big type options of the new-collection dialog.
class MushafCollectionKindCard extends StatelessWidget {
  const MushafCollectionKindCard({
    super.key,
    required this.kind,
    required this.selected,
    required this.color,
    required this.palette,
    required this.onTap,
  });

  final MushafCollectionKind kind;
  final bool selected;

  /// The chosen collection colour, so the selection already shows it.
  final Color color;
  final MushafPalette palette;

  /// Null when the type cannot be changed (a set with many verses).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final tint = selected ? color : palette.inkMuted;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: enabled || selected ? 1 : 0.45,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(context.corners.lg),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(
              vertical: context.insets.md,
              horizontal: context.insets.sm,
            ),
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.12) : palette.card,
              borderRadius: BorderRadius.circular(context.corners.lg),
              border: Border.all(
                color: selected ? color : palette.ink.withValues(alpha: 0.06),
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutBack,
                  scale: selected ? 1.1 : 1,
                  child: AppIcon(
                    kind == MushafCollectionKind.multiple
                        ? HugeIcons.strokeRoundedLayers01
                        : HugeIcons.strokeRoundedLocation01,
                    size: 26.sp,
                    color: tint,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  kind.title,
                  style: context.textStyles.titleSmall?.copyWith(
                    color: selected ? palette.ink : palette.inkMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  kind == MushafCollectionKind.multiple
                      ? context.l10n.qManyVerses
                      : context.l10n.qOnePlace,
                  style: context.textStyles.labelSmall?.copyWith(
                    color: palette.inkMuted,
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
