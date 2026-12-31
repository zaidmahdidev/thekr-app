import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/localization/app_language.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';

/// Says, in another language, that the content below is still in Arabic:
/// religious texts are translated only from trusted, reviewed sources.
/// Shows nothing in Arabic.
class ArabicOnlyNotice extends StatelessWidget {
  const ArabicOnlyNotice({super.key});

  @override
  Widget build(BuildContext context) {
    if (AppLanguage.isArabic) return const SizedBox.shrink();
    final colors = context.colors;
    return Container(
      margin: EdgeInsets.only(bottom: context.insets.md),
      padding: EdgeInsets.all(context.insets.md),
      decoration: BoxDecoration(
        color: colors.secondary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(context.corners.lg),
        border: Border.all(color: colors.secondary.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIcon(
            HugeIcons.strokeRoundedLanguageSkill,
            size: 18.sp,
            color: colors.secondary,
          ),
          SizedBox(width: context.insets.sm),
          Expanded(
            child: Text(
              context.l10n.arabicOnlyNotice,
              style: context.textStyles.bodySmall?.copyWith(
                color: colors.textPrimary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
