import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/router/app_router.dart';
import 'package:thekr_app/core/widgets/app_scaffold.dart';
import 'package:thekr_app/core/widgets/base_app_bar.dart';
import 'package:thekr_app/features/settings/providers/settings_provider.dart';
import 'package:thekr_app/features/settings/widgets/settings_section.dart';
import 'package:thekr_app/features/settings/widgets/settings_tile.dart';
import 'package:thekr_app/core/services/notification_service.dart';
import 'package:thekr_app/features/home/providers/prayer_provider.dart';
import 'package:thekr_app/features/prayer_times/providers/prayer_calc_provider.dart';
import 'package:thekr_app/features/settings/providers/athan_voice_provider.dart';
import 'package:thekr_app/features/settings/widgets/athan_voice_sheet.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

@RoutePage()
class AthanSettingsScreen extends ConsumerWidget {
  const AthanSettingsScreen({super.key});

  void _triggerRefresh(WidgetRef ref) {
    ref.read(prayerTimesProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return AppScaffold(
      title: context.l10n.settingsPrayerAlerts,
      body: ListView(
        padding: EdgeInsets.all(context.insets.lg),
        physics: const BouncingScrollPhysics(),
        children: [
          SettingsSection(
            children: [
              SettingsTile(
                title: context.l10n.calcTitle,
                subtitle: ref.watch(prayerCalcProvider).method.title,
                icon: HugeIcons.strokeRoundedCalculator,
                iconColor: context.colors.primary,
                onTap: () =>
                    context.router.push(const PrayerCalcSettingsRoute()),
              ),
              SettingsTile(
                title: context.l10n.athanVoice,
                subtitle: ref.watch(athanVoiceProvider).label,
                icon: HugeIcons.strokeRoundedVolumeHigh,
                iconColor: context.colors.secondary,
                onTap: () => showAthanVoiceSheet(context, ref),
              ),
            ],
          ),
          SizedBox(height: context.insets.lg),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.insets.sm),
            child: Text(
              context.l10n.athanPerPrayer,
              style: context.textStyles.titleMedium?.copyWith(
                color: context.colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: context.insets.sm),
          SettingsSection(
            children: [
              SettingsTile(
                title: context.l10n.fajrPrayer,
                icon: HugeIcons.strokeRoundedMoon02,
                iconColor: Colors.indigo,
                switchValue: settings.fajrAthanEnabled,
                onSwitchChanged: (val) {
                  ref.read(settingsProvider.notifier).toggleFajrAthan(val);
                  _triggerRefresh(ref);
                },
              ),
              SettingsTile(
                title: context.l10n.dhuhrPrayer,
                icon: HugeIcons.strokeRoundedSun03,
                iconColor: Colors.orange,
                switchValue: settings.dhuhrAthanEnabled,
                onSwitchChanged: (val) {
                  ref.read(settingsProvider.notifier).toggleDhuhrAthan(val);
                  _triggerRefresh(ref);
                },
              ),
              SettingsTile(
                title: context.l10n.asrPrayer,
                icon: HugeIcons.strokeRoundedSun01,
                iconColor: Colors.amber,
                switchValue: settings.asrAthanEnabled,
                onSwitchChanged: (val) {
                  ref.read(settingsProvider.notifier).toggleAsrAthan(val);
                  _triggerRefresh(ref);
                },
              ),
              SettingsTile(
                title: context.l10n.maghribPrayer,
                icon: HugeIcons.strokeRoundedMoon02,
                iconColor: Colors.deepOrange,
                switchValue: settings.maghribAthanEnabled,
                onSwitchChanged: (val) {
                  ref.read(settingsProvider.notifier).toggleMaghribAthan(val);
                  _triggerRefresh(ref);
                },
              ),
              SettingsTile(
                title: context.l10n.ishaPrayer,
                icon: HugeIcons.strokeRoundedStar,
                iconColor: Colors.deepPurple,
                switchValue: settings.ishaAthanEnabled,
                onSwitchChanged: (val) {
                  ref.read(settingsProvider.notifier).toggleIshaAthan(val);
                  _triggerRefresh(ref);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
