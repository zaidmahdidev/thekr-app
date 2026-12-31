import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_bottom_sheet.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';
import 'package:thekr_app/core/localization/app_language.dart';

class ShareOption {
  final AppIconData icon;
  final String label;
  final VoidCallback onTap;

  ShareOption({required this.icon, required this.label, required this.onTap});

  factory ShareOption.text({required VoidCallback onTap}) {
    return ShareOption(
      icon: HugeIcons.strokeRoundedTextFont,
      label: AppLanguage.l10n.shareAsText,
      onTap: onTap,
    );
  }

  factory ShareOption.image({required VoidCallback onTap}) {
    return ShareOption(
      icon: HugeIcons.strokeRoundedImage01,
      label: AppLanguage.l10n.shareAsImage,
      onTap: onTap,
    );
  }
}

class ShareOptionsSheet extends StatelessWidget {
  final List<ShareOption> options;

  const ShareOptionsSheet({super.key, required this.options});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < options.length; i++) ...[
          _buildOption(context, options[i]),
          if (i < options.length - 1)
            Divider(
              height: 1,
              thickness: 0.5,
              color: context.colors.textSecondary.withValues(alpha: 0.05),
            ),
        ],
        SizedBox(height: context.insets.sm),
      ],
    );
  }

  Widget _buildOption(BuildContext context, ShareOption option) {
    final isText = option.icon == HugeIcons.strokeRoundedTextFont;
    final color = isText ? Colors.blue : Colors.amber;
    final subtitle = isText
        ? context.l10n.shareAsTextHint
        : context.l10n.shareAsImageHint;

    return InkWell(
      onTap: () {
        Navigator.pop(context);
        option.onTap();
      },
      borderRadius: BorderRadius.circular(context.corners.md),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: context.insets.md,
          horizontal: context.insets.sm,
        ),
        child: Row(
          children: [
            Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(context.corners.md),
              ),
              child: AppIcon(option.icon, color: color, size: 22.sp),
            ),
            SizedBox(width: context.insets.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.label,
                    style: context.textStyles.bodyLarge?.copyWith(
                      color: context.colors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: context.textStyles.labelMedium?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            AppIcon(
              HugeIcons.strokeRoundedArrowRight01,
              color: context.colors.textSecondary.withValues(alpha: 0.2),
              size: 14.sp,
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> show({
    required BuildContext context,
    required List<ShareOption> options,
    String? title,
  }) {
    return AppBottomSheet.show(
      context: context,
      title: title ?? context.l10n.shareOptions,
      child: ShareOptionsSheet(options: options),
    );
  }
}
