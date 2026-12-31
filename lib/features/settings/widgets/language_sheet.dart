import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/extensions/ui_extension.dart';
import 'package:thekr_app/core/localization/app_language.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/settings/providers/settings_provider.dart';

/// The app's languages, each written in itself; a tap switches at once.
class LanguageSheet extends ConsumerWidget {
  const LanguageSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(settingsProvider.select((s) => s.languageCode));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final code in AppLanguage.codes)
          Padding(
            padding: EdgeInsets.only(bottom: context.insets.sm),
            child: _Option(
              name: AppLanguage.names[code] ?? code,
              selected: code == current,
              onTap: () {
                ref.read(settingsProvider.notifier).setLanguage(code);
                context.pop();
              },
            ),
          ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.lg);
    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(context.insets.md),
        decoration: BoxDecoration(
          color: selected
              ? context.colors.primary.withValues(alpha: 0.06)
              : context.colors.background,
          borderRadius: radius,
          border: Border.all(
            color: selected
                ? context.colors.primary
                : context.colors.textSecondary.withValues(alpha: 0.12),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: context.textStyles.bodyLarge?.copyWith(
                  fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                  color: selected
                      ? context.colors.primary
                      : context.colors.textPrimary,
                ),
              ),
            ),
            if (selected)
              AppIcon(
                HugeIcons.strokeRoundedTick02,
                color: context.colors.primary,
                size: 18.sp,
              ),
          ],
        ),
      ),
    );
  }
}
