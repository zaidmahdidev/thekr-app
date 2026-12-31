import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/extensions/ui_extension.dart';
import 'package:thekr_app/core/widgets/widgets.dart';
import 'package:thekr_app/features/azkar/providers/user_azkar_provider.dart';
import 'package:thekr_app/features/azkar/widgets/user_thikr_card.dart';
import 'package:thekr_app/features/azkar/widgets/add_thikr_sheet.dart';
import 'package:thekr_app/features/settings/providers/settings_provider.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

@RoutePage()
class UserAzkarScreen extends ConsumerWidget {
  const UserAzkarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAthkar = ref.watch(userAzkarProvider);

    return AppScaffold(
      appBar: BaseAppBar(
        title: context.l10n.qMyAdhkar,
        actions: [
          IconButton(
            icon: const AppIcon(HugeIcons.strokeRoundedZoomIn),
            onPressed: () {
              final currentSize = ref.read(settingsProvider).fontSize;
              if (currentSize < SettingsState.maxFontSize) {
                ref.read(settingsProvider.notifier).updateFontSize(currentSize + SettingsState.fontSizeStep);
              }
            },
          ),
          IconButton(
            icon: const AppIcon(HugeIcons.strokeRoundedZoomOut),
            onPressed: () {
              final currentSize = ref.read(settingsProvider).fontSize;
              if (currentSize > SettingsState.minFontSize) {
                ref.read(settingsProvider.notifier).updateFontSize(currentSize - SettingsState.fontSizeStep);
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSheet(context),
        backgroundColor: context.colors.primary,
        child: const AppIcon(HugeIcons.strokeRoundedAdd01, color: Colors.white),
      ),
      body: userAthkar.isEmpty
          ? _buildEmptyState(context)
          : ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.all(context.insets.md),
              itemCount: userAthkar.length,
              itemBuilder: (context, index) {
                final thikr = userAthkar[index];
                return UserThikrCard(key: ValueKey(thikr.id), thikr: thikr);
              },
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppIcon(
            HugeIcons.strokeRoundedSparkles,
            size: 80.sp,
            color: context.colors.primary.withValues(alpha: 0.2),
          ),
          SizedBox(height: 16.h),
          Text(context.l10n.qNoAdhkarAddedYet, style: context.textStyles.bodyLarge),
          SizedBox(height: 8.h),
          Text(
            context.l10n.qAddYourOwnAdhkarAnd,
            style: context.textStyles.bodyMedium?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          SizedBox(height: 24.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.w),
            child: AppButton(
              text: context.l10n.qAddANewDhikr,
              onTap: () => _showAddSheet(context),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddSheet(BuildContext context) {
    context.showSheet(title: context.l10n.qAddANewDhikr, child: const AddThikrSheet());
  }
}
