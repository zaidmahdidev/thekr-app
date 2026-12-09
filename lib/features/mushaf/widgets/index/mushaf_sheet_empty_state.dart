import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// Calm, helpful message for an empty list: what happened and what to try.
class MushafSheetEmptyState extends StatelessWidget {
  const MushafSheetEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.palette,
    this.message,
    this.action,
  });

  final AppIconData icon;
  final String title;
  final String? message;
  final MushafPalette palette;

  /// Optional button under the message (e.g. turn off whole-word search).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.insets.xl,
          vertical: context.insets.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(context.insets.md),
              decoration: BoxDecoration(
                color: palette.brand.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: AppIcon(icon, size: 30.sp, color: palette.brand),
            ),
            SizedBox(height: context.insets.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.textStyles.titleMedium?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (message != null) ...[
              SizedBox(height: context.insets.sm),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: context.textStyles.bodyMedium?.copyWith(
                  color: palette.inkMuted,
                  height: 1.6,
                ),
              ),
            ],
            if (action != null) ...[
              SizedBox(height: context.insets.md),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
