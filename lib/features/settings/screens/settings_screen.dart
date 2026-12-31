import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/settings/providers/settings_provider.dart';
import 'package:thekr_app/core/widgets/widgets.dart';
import 'package:thekr_app/features/account/widgets/account_card.dart';
import 'package:thekr_app/features/settings/widgets/developer_social_card.dart';
import 'package:thekr_app/features/settings/widgets/settings_section.dart';
import 'package:thekr_app/features/settings/widgets/settings_tile.dart';
import 'package:thekr_app/core/utils/url_helper.dart';
import 'package:thekr_app/core/services/review_service.dart';
import 'package:thekr_app/core/router/app_router.dart';
import 'package:thekr_app/core/utils/constants/app_constants.dart';
import 'package:thekr_app/features/settings/widgets/app_share_sheet.dart';
import 'package:thekr_app/core/providers/feature_badge_provider.dart';
import 'package:thekr_app/core/widgets/new_feature_badge.dart';
import 'package:thekr_app/features/settings/widgets/durood_settings_sheet.dart';
import 'package:thekr_app/features/settings/widgets/font_size_settings_sheet.dart';
import 'package:thekr_app/features/settings/widgets/theme_settings_sheet.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/core/utils/constants/app_icons.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/features/settings/widgets/language_sheet.dart';
import 'package:thekr_app/core/localization/app_language.dart';
import 'package:thekr_app/core/extensions/ui_extension.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

@RoutePage()
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Settings are loaded automatically via settingsProvider
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? context.l10n.timeAm : context.l10n.timePm;
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  String _getThemeName(AppThemeType type) {
    switch (type) {
      case AppThemeType.defaultTheme:
        return context.l10n.themeEmerald;
      case AppThemeType.desert:
        return context.l10n.themeDesert;
      case AppThemeType.forest:
        return context.l10n.themeForest;
    }
  }

  Future<void> _selectMorningTime(TimeOfDay currentTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: currentTime,
    );
    if (picked != null) {
      ref.read(settingsProvider.notifier).updateMorningTime(picked);
    }
  }

  Future<void> _selectEveningTime(TimeOfDay currentTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: currentTime,
    );
    if (picked != null) {
      ref.read(settingsProvider.notifier).updateEveningTime(picked);
    }
  }

  Future<void> _updateMorningNotification(bool val) async {
    ref.read(settingsProvider.notifier).toggleMorningNotification(val);
    if (val) {
      showToast(text: context.l10n.settingsMorningOn);
    } else {
      showToast(text: context.l10n.settingsMorningOff);
    }
  }

  Future<void> _updateEveningNotification(bool val) async {
    ref.read(settingsProvider.notifier).toggleEveningNotification(val);
    if (val) {
      showToast(text: context.l10n.settingsEveningOn);
    } else {
      showToast(text: context.l10n.settingsEveningOff);
    }
  }

  Future<void> _updateFridayNotification(bool val) async {
    ref.read(settingsProvider.notifier).toggleFridayNotification(val);
    if (val) {
      showToast(text: context.l10n.settingsKahfOn);
    } else {
      showToast(text: context.l10n.settingsKahfOff);
    }
  }

  Future<void> _selectWirdTime(TimeOfDay currentTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: currentTime,
    );
    if (picked != null) {
      ref.read(settingsProvider.notifier).updateWirdTime(picked);
    }
  }

  Future<void> _updateWirdNotification(bool val) async {
    ref.read(settingsProvider.notifier).toggleWirdNotification(val);
    if (val) {
      showToast(text: context.l10n.settingsWirdOn);
    } else {
      showToast(text: context.l10n.settingsWirdOff);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return AppScaffold(
      title: context.l10n.settingsTitle,
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(color: context.colors.primary),
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: context.insets.md,
                vertical: context.insets.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AccountCard(),
                  SectionHeader(title: context.l10n.settingsLookSection),
                  SettingsSection(
                    children: [
                      SettingsTile(
                        title: context.l10n.settingsLanguage,
                        subtitle:
                            AppLanguage.names[settings.languageCode] ??
                            settings.languageCode,
                        icon: HugeIcons.strokeRoundedLanguageSkill,
                        iconColor: context.colors.primary,
                        onTap: () => context.showSheet<void>(
                          title: context.l10n.settingsLanguage,
                          child: const LanguageSheet(),
                        ),
                      ),
                      SettingsTile(
                        title: context.l10n.settingsDarkMode,
                        subtitle: Theme.of(context).brightness == Brightness.dark
                            ? context.l10n.commonOn
                            : context.l10n.commonOff,
                        icon: HugeIcons.strokeRoundedMoon02,
                        iconColor: context.colors.primary,
                        switchValue:
                            Theme.of(context).brightness == Brightness.dark,
                        onSwitchChanged: (val) => ref
                            .read(settingsProvider.notifier)
                            .toggleTheme(val ? ThemeMode.dark : ThemeMode.light),
                      ),
                      SettingsTile(
                        title: context.l10n.settingsAppColors,
                        subtitle: _getThemeName(settings.appTheme),
                        icon: HugeIcons.strokeRoundedPalette,
                        iconColor: context.colors.secondary,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                color: context.colors.background,
                                borderRadius:
                                    BorderRadius.circular(context.corners.rc360),
                                border: Border.all(
                                  color: context.colors.textSecondary
                                      .withValues(alpha: 0.15),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 11.w,
                                    height: 11.w,
                                    decoration: BoxDecoration(
                                      color: context.colors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  Container(
                                    width: 11.w,
                                    height: 11.w,
                                    decoration: BoxDecoration(
                                      color: context.colors.secondary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: context.insets.sm),
                            AppIcon(
                              HugeIcons.strokeRoundedArrowRight01,
                              size: 16.sp,
                              color: context.colors.textSecondary,
                            ),
                          ],
                        ),
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: Colors.transparent,
                            isScrollControlled: true,
                            builder: (context) => const ThemeSettingsSheet(),
                          );
                        },
                      ),
                      SettingsTile(
                        title: context.l10n.settingsReadingFontSize,
                        subtitle:
                            context.l10n.settingsFontPoints(settings.fontSize.toInt()),
                        icon: HugeIcons.strokeRoundedTextFont,
                        iconColor: context.colors.primary,
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: Colors.transparent,
                            isScrollControlled: true,
                            builder: (context) => const FontSizeSettingsSheet(),
                          );
                        },
                      ),
                      SettingsTile(
                        title: context.l10n.settingsHomeLayout,
                        subtitle: context.l10n.settingsHomeLayoutHint,
                        icon: HugeIcons.strokeRoundedDashboardSquare01,
                        iconColor: context.colors.primary,
                        onTap: () => context.router.push(
                          const CustomizeHomeLayoutRoute(),
                        ),
                      ),
                      SettingsTile(
                        title: context.l10n.settingsShareCard,
                        subtitle: context.l10n.settingsShareCardHint,
                        icon: HugeIcons.strokeRoundedSparkles,
                        iconColor: context.colors.secondary,
                        onTap: () =>
                            context.pushRoute(const CustomizeShareCardRoute()),
                      ),
                      Padding(
                        padding: EdgeInsets.only(bottom: context.insets.sm),
                        child: SettingsTile(
                          title: context.l10n.settingsMyAdhkar,
                          subtitle: context.l10n.settingsMyAdhkarHint,
                          icon: HugeIcons.strokeRoundedBookmarkCheck01,
                          iconColor: context.colors.primary,
                          onTap: () =>
                              context.router.push(const UserAzkarRoute()),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: context.insets.md),
                  SectionHeader(title: context.l10n.settingsAlertsSection),
                  SettingsSection(
                    children: [
                      NewFeatureBadge(
                        featureId: 'prayer_alerts',
                        addedInVersion: '1.3.1',
                        child: SettingsTile(
                          title: context.l10n.settingsPrayerAlerts,
                          subtitle: context.l10n.settingsPrayerAlertsHint,
                          icon: HugeIcons.strokeRoundedNotification01,
                          iconColor: context.colors.primary,
                          onTap: () {
                            ref.read(featureBadgeProvider.notifier).recordFeatureClick('prayer_alerts');
                            context.router.push(const AthanSettingsRoute());
                          },
                        ),
                      ),
                      NewFeatureBadge(
                        featureId: 'durood_reminder',
                        addedInVersion: '1.3.1',
                        child: SettingsTile(
                          title: context.l10n.duroodTitle,
                          subtitle: settings.duroodInterval == 0 
                              ? context.l10n.reminderOff
                              : settings.duroodInterval == 30
                                  ? context.l10n.duroodHalfHour 
                              : settings.duroodInterval == 60 
                                  ? context.l10n.duroodHour 
                                  : settings.duroodInterval == 10080 
                                      ? context.l10n.duroodFriday 
                                      : settings.duroodInterval == 1440 
                                          ? context.l10n.duroodDaily 
                                          : context.l10n.duroodEveryHours(settings.duroodInterval ~/ 60),
                          icon: HugeIcons.strokeRoundedMosque01,
                          iconColor: Colors.teal,
                          onTap: () {
                            ref.read(featureBadgeProvider.notifier).recordFeatureClick('durood_reminder');
                            showModalBottomSheet(
                              context: context,
                              backgroundColor: Colors.transparent,
                              isScrollControlled: true,
                              builder: (context) => const DuroodSettingsSheet(),
                            );
                          },
                        ),
                      ),
                      SettingsTile(
                        title: context.l10n.morningAdhkar,
                        subtitle: settings.morningNotificationEnabled
                            ? context.l10n.reminderDaily
                            : context.l10n.reminderOff,
                        icon: HugeIcons.strokeRoundedSun03,
                        iconColor: Colors.orange,
                        switchValue: settings.morningNotificationEnabled,
                        onSwitchChanged: _updateMorningNotification,
                        switchValueLabel: _formatTime(
                          settings.morningNotificationTime,
                        ),
                        onValueTap: () =>
                            _selectMorningTime(settings.morningNotificationTime),
                      ),
                      SettingsTile(
                        title: context.l10n.eveningAdhkar,
                        subtitle: settings.eveningNotificationEnabled
                            ? context.l10n.reminderDaily
                            : context.l10n.reminderOff,
                        icon: HugeIcons.strokeRoundedMoon02,
                        iconColor: Colors.blueAccent,
                        switchValue: settings.eveningNotificationEnabled,
                        onSwitchChanged: _updateEveningNotification,
                        switchValueLabel: _formatTime(
                          settings.eveningNotificationTime,
                        ),
                        onValueTap: () =>
                            _selectEveningTime(settings.eveningNotificationTime),
                      ),
                      SettingsTile(
                        title: context.l10n.settingsWirdReminder,
                        subtitle: settings.wirdNotificationEnabled
                            ? context.l10n.reminderDaily
                            : context.l10n.reminderOff,
                        icon: HugeIcons.strokeRoundedBookOpen01,
                        iconColor: context.colors.primary,
                        switchValue: settings.wirdNotificationEnabled,
                        onSwitchChanged: _updateWirdNotification,
                        switchValueLabel: _formatTime(
                          settings.wirdNotificationTime,
                        ),
                        onValueTap: () =>
                            _selectWirdTime(settings.wirdNotificationTime),
                      ),
                      SettingsTile(
                        title: context.l10n.settingsKahfReminder,
                        subtitle: settings.fridayNotificationEnabled
                            ? context.l10n.settingsKahfWhen
                            : context.l10n.reminderOff,
                        icon: HugeIcons.strokeRoundedBookOpenText,
                        iconColor: Colors.green,
                        switchValue: settings.fridayNotificationEnabled,
                        onSwitchChanged: _updateFridayNotification,
                      ),
                    ],
                  ),
                  SizedBox(height: context.insets.md),
                  SectionHeader(title: context.l10n.settingsSupportSection),
                  SettingsSection(
                    children: [
                      SettingsTile(
                        title: context.l10n.settingsRate,
                        icon: HugeIcons.strokeRoundedStar,
                        iconColor: Colors.amber,
                        onTap: () => ReviewService.requestManualReview(),
                      ),
                      SettingsTile(
                        title: context.l10n.settingsContact,
                        icon: HugeIcons.strokeRoundedWhatsapp,
                        iconColor: Colors.teal,
                        onTap: () => UrlHelper.launchWhatsApp(
                          phone: AppConstants.whatsappNumber,
                          message: context.l10n.settingsContactMessage,
                        ),
                      ),
                      SettingsTile(
                        title: context.l10n.settingsPrivacy,
                        icon: HugeIcons.strokeRoundedSecurityCheck,
                        iconColor: Colors.redAccent,
                        onTap: () =>
                            UrlHelper.launchURL(AppConstants.privacyPolicyUrl),
                      ),
                      SettingsTile(
                        title: context.l10n.settingsShareApp,
                        icon: AppIcons.share,
                        iconColor: Colors.purple,
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: Colors.transparent,
                            isScrollControlled: true,
                            builder: (context) => const AppShareSheet(),
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: context.insets.xl),
                  Column(
                    children: [
                      Text(
                        context.l10n.settingsMadeBy,
                        style: context.textStyles.labelMedium?.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      ),
                      SizedBox(height: context.insets.sm),
                      Text(
                        AppConstants.developerName,
                        style: context.textStyles.bodyLarge?.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: context.insets.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          DeveloperSocialCard(
                            icon: HugeIcons.strokeRoundedGlobe02,
                            color: Colors.blue,
                            onTap: () =>
                                UrlHelper.launchURL(AppConstants.websiteUrl),
                          ),
                          SizedBox(width: context.insets.md),
                          DeveloperSocialCard(
                            icon: HugeIcons.strokeRoundedMail01,
                            color: Colors.redAccent,
                            onTap: () => UrlHelper.launchURL(
                              'mailto:${AppConstants.supportEmail}',
                            ),
                          ),
                          SizedBox(width: context.insets.md),
                          DeveloperSocialCard(
                            icon: HugeIcons.strokeRoundedWhatsapp,
                            color: Colors.green,
                            onTap: () => UrlHelper.launchWhatsApp(
                              phone: AppConstants.developerNumber,
                            ),
                          ),
                          SizedBox(width: context.insets.md),
                          DeveloperSocialCard(
                            icon: HugeIcons.strokeRoundedCall,
                            color: Colors.cyan,
                            onTap: () => UrlHelper.launchPhone(
                              AppConstants.developerNumber,
                            ),
                          ),
                          SizedBox(width: context.insets.md),
                          DeveloperSocialCard(
                            icon: HugeIcons.strokeRoundedGithub,
                            color: context.colors.textPrimary,
                            onTap: () =>
                                UrlHelper.launchURL(AppConstants.githubUrl),
                          ),
                        ],
                      ),
                      SizedBox(height: context.insets.lg),
                      Text(
                        context.l10n.settingsVersion(AppConstants.versionLabel),
                        style: context.textStyles.labelMedium?.copyWith(
                          color: context.colors.textPrimary.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                      SizedBox(height: context.insets.sm),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
