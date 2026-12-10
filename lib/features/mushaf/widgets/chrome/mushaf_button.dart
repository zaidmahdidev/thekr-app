import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';

/// The reader's buttons: [primary] (filled, the main action of a sheet or
/// card) or [secondary] (outlined, the alternative).
enum MushafButtonKind { primary, secondary }

/// The one button of the reader, so every action has the same height,
/// corners, type and icon size, in the reading theme's colours. Its width
/// follows the layout (full in a sheet's footer, shared in a row).
class MushafButton extends ConsumerWidget {
  const MushafButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = MushafButtonKind.primary,
    this.busy = false,
  });

  /// Working (e.g. making an image): a small spinner takes the icon's place.
  final bool busy;

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final AppIconData? icon;
  final MushafButtonKind kind;

  /// Height of every reader button.
  static double get height => 50.h;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final primary = kind == MushafButtonKind.primary;
    final enabled = onPressed != null;
    final fg = primary
        ? palette.onBrand
        : enabled
        ? palette.brand
        : palette.inkMuted;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(context.corners.md),
    );
    final size = Size(0, height);
    final padding = EdgeInsets.symmetric(horizontal: 16.w);

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy) ...[
          SizedBox.square(
            dimension: 16.sp,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          ),
          SizedBox(width: 8.w),
        ] else if (icon != null) ...[
          AppIcon(icon!, size: 18.sp, color: fg),
          SizedBox(width: 6.w),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.labelLarge?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );

    if (primary) {
      return FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: palette.brand,
          foregroundColor: palette.onBrand,
          disabledBackgroundColor: palette.brand.withValues(alpha: 0.3),
          disabledForegroundColor: palette.onBrand,
          minimumSize: size,
          padding: padding,
          shape: shape,
          elevation: enabled ? 2 : 0,
          shadowColor: palette.brand.withValues(alpha: 0.45),
        ),
        child: content,
      );
    }
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.brand,
        minimumSize: size,
        padding: padding,
        shape: shape,
        side: BorderSide(
          color: (enabled ? palette.brand : palette.inkMuted).withValues(
            alpha: 0.5,
          ),
        ),
      ),
      child: content,
    );
  }
}
