import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/services/notification_service.dart';
import 'package:thekr_app/core/utils/constants/app_assets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/features/settings/providers/settings_provider.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

class DuroodSettingsSheet extends ConsumerStatefulWidget {
  const DuroodSettingsSheet({super.key});

  @override
  ConsumerState<DuroodSettingsSheet> createState() => _DuroodSettingsSheetState();
}

class _DuroodSettingsSheetState extends ConsumerState<DuroodSettingsSheet> {
  int _selectedInterval = 0;

  @override
  void initState() {
    super.initState();
    _loadCurrentInterval();
  }

  Future<void> _loadCurrentInterval() async {
    final interval = await SettingsService.getDuroodInterval();
    if (!mounted) return;
    setState(() {
      _selectedInterval = interval;
    });
  }

  Future<void> _updateInterval(int minutes) async {
    // Read before awaiting: the sheet may be closed when saving ends.
    final settings = ref.read(settingsProvider.notifier);
    await SettingsService.setDuroodInterval(minutes);
    settings.updateDuroodInterval(minutes);
    if (!mounted) return;
    setState(() {
      _selectedInterval = minutes;
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.corners.xl),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: -50,
            left: -50,
            child: Opacity(
              opacity: 0.05,
              child: Image.asset(AppAssets.bg, width: 250.w),
            ),
          ),
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(context.insets.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle bar
                  Container(
                    width: 40.w,
                    height: 4.h,
                    margin: EdgeInsets.only(bottom: context.insets.lg),
                    decoration: BoxDecoration(
                      color: context.colors.textSecondary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(context.corners.sm),
                    ),
                  ),

                  Text(
                    context.l10n.duroodTitle,
                    style: context.textStyles.titleSmall?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: context.insets.sm),

                  Text(
                    context.l10n.duroodHint,
                    textAlign: TextAlign.center,
                    style: context.textStyles.bodySmall?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),

                  SizedBox(height: context.insets.lg),

                  _buildOption(
                    title: context.l10n.duroodHalfHour,
                    minutes: 30,
                    icon: HugeIcons.strokeRoundedTimer02,
                  ),
                  _buildOption(
                    title: context.l10n.duroodHour,
                    minutes: 60,
                    icon: HugeIcons.strokeRoundedHourglass,
                  ),
                  _buildOption(
                    title: context.l10n.duroodThreeHours,
                    minutes: 180,
                    icon: HugeIcons.strokeRoundedClock01,
                  ),
                  _buildOption(
                    title: context.l10n.duroodSixHours,
                    minutes: 360,
                    icon: HugeIcons.strokeRoundedTimer02,
                  ),
                  _buildOption(
                    title: context.l10n.duroodDaily,
                    minutes: 1440,
                    icon: HugeIcons.strokeRoundedCalendar03,
                  ),
                  _buildOption(
                    title: context.l10n.duroodFriday,
                    minutes: 10080,
                    icon: HugeIcons.strokeRoundedSparkles,
                  ),
                  _buildOption(
                    title: context.l10n.duroodStop,
                    minutes: 0,
                    icon: HugeIcons.strokeRoundedNotificationOff01,
                    isDestructive: true,
                  ),

                  SizedBox(height: MediaQuery.of(context).padding.bottom + 8.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required String title,
    required int minutes,
    required AppIconData icon,
    bool isDestructive = false,
  }) {
    final isSelected = _selectedInterval == minutes;
    
    return InkWell(
      onTap: () => _updateInterval(minutes),
      borderRadius: BorderRadius.circular(context.corners.md),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.insets.md,
          vertical: context.insets.sm,
        ),
        margin: EdgeInsets.only(bottom: context.insets.sm),
        decoration: BoxDecoration(
          color: isSelected 
              ? context.colors.primary.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(context.corners.md),
          border: Border.all(
            color: isSelected
                ? context.colors.primary.withValues(alpha: 0.3)
                : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            AppIcon(
              icon,
              color: isDestructive 
                  ? Colors.redAccent 
                  : (isSelected ? context.colors.primary : context.colors.textSecondary),
              size: 24.sp,
            ),
            SizedBox(width: context.insets.md),
            Expanded(
              child: Text(
                title,
                style: context.textStyles.bodyMedium?.copyWith(
                  color: isDestructive 
                      ? Colors.redAccent 
                      : (isSelected ? context.colors.primary : context.colors.textPrimary),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
              AppIcon(
                HugeIcons.strokeRoundedCheckmarkCircle02,
                color: context.colors.primary,
                size: 20.sp,
              ),
          ],
        ),
      ),
    );
  }
}
