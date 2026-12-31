import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Top of every reader sheet: drag handle, title (and subtitle), optional
/// buttons, and a close button.
///
/// A sheet whose body scrolls cannot be closed by dragging that body (the
/// drag scrolls it), so every sheet gets a visible way out.
class MushafSheetHeader extends StatelessWidget {
  const MushafSheetHeader({
    super.key,
    required this.palette,
    this.title,
    this.subtitle,
    this.actions = const [],
    this.onClose,
  });

  final MushafPalette palette;
  final String? title;
  final String? subtitle;
  final List<Widget> actions;

  /// Defaults to closing the sheet.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        context.insets.md,
        context.insets.sm,
        4.w,
        context.insets.sm,
      ),
      child: Column(
        children: [
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: palette.ink.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(context.corners.sm),
            ),
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title != null)
                      Text(
                        title!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.titleMedium?.copyWith(
                          color: palette.ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.labelMedium?.copyWith(
                          color: palette.inkMuted,
                        ),
                      ),
                  ],
                ),
              ),
              ...actions,
              IconButton(
                tooltip: context.l10n.commonClose,
                onPressed: onClose ?? () => Navigator.of(context).maybePop(),
                icon: AppIcon(
                  HugeIcons.strokeRoundedCancel01,
                  size: 22.sp,
                  color: palette.inkMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
