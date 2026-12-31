import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Floating "deleted · تراجع" banner of the drawer. It lives inside the
/// drawer (not a SnackBar of the screen below) so it is always visible
/// right where the deletion happened.
class MushafUndoBanner extends StatelessWidget {
  const MushafUndoBanner({
    super.key,
    required this.message,
    required this.palette,
    required this.onUndo,
    required this.onDismiss,
  });

  final String message;
  final MushafPalette palette;
  final VoidCallback onUndo;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    // Inverted colours, like a snackbar, so it stands out from the cards.
    final background = palette.ink;
    final foreground = palette.page;
    return Material(
      color: background,
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: 0.3),
      borderRadius: BorderRadius.circular(context.corners.lg),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: context.insets.md,
          end: 4.w,
          top: 4.h,
          bottom: 4.h,
        ),
        child: Row(
          children: [
            AppIcon(
              HugeIcons.strokeRoundedDelete02,
              size: 18.sp,
              color: foreground.withValues(alpha: 0.7),
            ),
            SizedBox(width: context.insets.sm),
            Expanded(
              child: Text(
                message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.bodyMedium?.copyWith(
                  color: foreground,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () {
                onUndo();
              },
              style: TextButton.styleFrom(foregroundColor: palette.accent),
              icon: AppIcon(
                HugeIcons.strokeRoundedUndo02,
                size: 18.sp,
                color: palette.accent,
              ),
              label: Text(
                context.l10n.qUndo,
                style: context.textStyles.labelLarge?.copyWith(
                  color: palette.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: context.l10n.qHide,
              visualDensity: VisualDensity.compact,
              onPressed: onDismiss,
              icon: AppIcon(
                HugeIcons.strokeRoundedCancel01,
                size: 16.sp,
                color: foreground.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
