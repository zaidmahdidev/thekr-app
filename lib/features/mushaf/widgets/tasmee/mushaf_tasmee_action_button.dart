import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// How prominent a tasmee action is.
enum MushafTasmeeActionStyle {
  /// The main action: brand fill.
  filled,

  /// A secondary action: a soft card fill.
  tonal,

  /// A quiet action: text only.
  plain,
}

/// Button of the tasmee card and sheets, in the reader's colours.
class MushafTasmeeActionButton extends StatelessWidget {
  const MushafTasmeeActionButton({
    super.key,
    required this.palette,
    required this.label,
    required this.onTap,
    this.icon,
    this.style = MushafTasmeeActionStyle.tonal,
    this.busy = false,
  });

  final MushafPalette palette;
  final String label;
  final AppIconData? icon;
  final MushafTasmeeActionStyle style;

  /// Null while unavailable.
  final VoidCallback? onTap;

  /// Shows a small spinner in place of the icon.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final (Color fill, Color ink) = switch (style) {
      MushafTasmeeActionStyle.filled => (palette.brand, palette.onBrand),
      MushafTasmeeActionStyle.tonal => (palette.card, palette.ink),
      MushafTasmeeActionStyle.plain => (
        palette.card.withValues(alpha: 0),
        palette.inkMuted,
      ),
    };
    final radius = BorderRadius.circular(context.corners.lg);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: fill,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 44.h),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy)
                    SizedBox(
                      width: 16.w,
                      height: 16.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: ink,
                      ),
                    )
                  else if (icon != null)
                    AppIcon(icon!, size: 18.sp, color: ink),
                  if (busy || icon != null) SizedBox(width: 6.w),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.labelLarge?.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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
