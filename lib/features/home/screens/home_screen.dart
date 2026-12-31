import 'package:thekr_app/core/localization/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:auto_route/auto_route.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:intl/intl.dart' as intl;
import 'package:hijri/hijri_calendar.dart';

import 'package:geolocator/geolocator.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/services/prayer_service.dart';
import 'package:thekr_app/core/services/location_permission_service.dart';
import 'package:thekr_app/core/services/notification_service.dart';
import 'package:thekr_app/features/home/providers/prayer_provider.dart';
import 'package:thekr_app/features/home/providers/time_provider.dart';
import 'package:thekr_app/features/prayer_times/providers/prayer_times_providers.dart';
import 'package:thekr_app/features/home/widgets/prayer_times_card.dart';
import 'package:thekr_app/features/home/widgets/home_app_bar.dart';
import 'package:thekr_app/features/home/widgets/home_features_grid.dart';
import 'package:thekr_app/features/home/widgets/home_habits_card.dart';
import 'package:thekr_app/core/utils/enums/prayer_enum.dart';
import 'package:thekr_app/features/home/models/app_prayer_times.dart';
import 'package:thekr_app/features/home/widgets/inspiration_carousel.dart';
import 'package:thekr_app/features/home/widgets/home_dynamic_sections.dart';
import 'package:thekr_app/features/home/widgets/share_app_card.dart';
import 'package:thekr_app/core/widgets/toast_utils.dart';
import 'package:thekr_app/features/settings/providers/settings_provider.dart';
import 'package:thekr_app/features/home/widgets/branded_refresh_header.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

@RoutePage()
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  DateTime? _lastPressedAt;
  bool _locating = false;

  /// Makes the page read the saved location and times again.
  void _reloadPrayerData() {
    ref.invalidate(prayerLocationProvider);
    ref.invalidate(prayerTimesProvider);
    ref.invalidate(tomorrowPrayerTimesProvider);
  }

  /// The button of the card: allow the location if needed, then read it. If the
  /// phone's location is off, Google's "Turn on" dialog is shown in the app.
  Future<void> _getLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.deniedForever) {
        showToast(text: AppLanguage.l10n.locationPermissionHint);
        return;
      }
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          return;
        }
      }
      final ok = await PrayerService.refreshLocation();
      if (!ok && mounted) {
        showToast(text: AppLanguage.l10n.locationFailed);
      }
    } finally {
      if (mounted) setState(() => _locating = false);
      ref.invalidate(prayerLocationProvider);
      ref.invalidate(prayerTimesProvider);
      ref.invalidate(tomorrowPrayerTimesProvider);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HijriCalendar.setLocal(AppLanguage.code);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForUpdate();
      _askForLocation();
    });
  }

  /// Asks for the location the first time the app is opened, after the
  /// notification permissions. When a settings page was in front, it asks
  /// again as soon as the app is back (see [didChangeAppLifecycleState]).
  Future<void> _askForLocation() async {
    final result = await LocationPermissionService.instance.askOnce(
      after: NotificationService.startupPermissions,
    );
    if (!mounted || result != LocationPromptResult.granted) return;
    ref.invalidate(prayerLocationProvider);
    ref.invalidate(prayerTimesProvider);
    ref.invalidate(tomorrowPrayerTimesProvider);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Automatic refresh when returning from permission dialog
      ref.invalidate(prayerLocationProvider);
      ref.invalidate(prayerTimesProvider);
      ref.invalidate(tomorrowPrayerTimesProvider);
      _askForLocation();
    }
  }

  Future<void> _checkForUpdate() async {
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        await InAppUpdate.performImmediateUpdate();
      }
    } catch (e) {
      debugPrint("Update feature not available: $e");
    }
  }

  String _formatRemainingTime(
    AppPrayerTimes? prayerTimes,
    AppPrayerTimes? tomorrowTimes,
    DateTime now,
  ) {
    if (prayerTimes == null) return "";

    final nextPrayer = prayerTimes.nextPrayer(now);
    DateTime? timeForNext;
    AppPrayer actualNext;

    if (nextPrayer == null) {
      if (tomorrowTimes != null) {
        actualNext = AppPrayer.fajr;
        timeForNext = tomorrowTimes.fajr;
      } else {
        return "";
      }
    } else {
      actualNext = nextPrayer;
      timeForNext = prayerTimes.getTimeFor(actualNext);
    }

    final name = actualNext.label;
    final diff = timeForNext.difference(now);
    if (diff.isNegative) return "";

    final hours = diff.inHours;
    final minutes = diff.inMinutes.remainder(60);
    final seconds = diff.inSeconds.remainder(60);

    return AppLanguage.l10n.homeRemaining('${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}', name);
  }

  @override
  Widget build(BuildContext context) {
    final prayerTimesAsync = ref.watch(prayerTimesProvider);
    final tomorrowTimesAsync = ref.watch(tomorrowPrayerTimesProvider);
    final currentTime = ref.watch(currentTimeProvider).value ?? DateTime.now();

    final prayerTimes = prayerTimesAsync.value;
    // Known only once it has been read: until then the card is just loading.
    final locationUnknown =
        ref.watch(prayerLocationProvider).value?.isKnown == false;
    final tomorrowTimes = tomorrowTimesAsync.value;

    final remainingTime = _formatRemainingTime(
      prayerTimes,
      tomorrowTimes,
      currentTime,
    );
    // Day and month names in the app's language, digits 0-9 (as the clock).
    final dayName = intl.DateFormat('EEEE', AppLanguage.code).format(currentTime);
    final todayDate = context.l10n.gregorianDate(
      currentTime.day,
      intl.DateFormat('MMMM', AppLanguage.code).format(currentTime),
      currentTime.year,
    );

    // Hijri Date Calculation
    final hijriNow = HijriCalendar.fromDate(currentTime);
    final hijriDate = context.l10n.hijriDate(
      hijriNow.hDay,
      hijriNow.getLongMonthName(),
      hijriNow.hYear,
    );

    final nextPrayer = prayerTimes?.nextPrayer(currentTime);
    final settings = ref.watch(settingsProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _exitMethod(context);
      },
      child: Scaffold(
        backgroundColor: context.colors.background,
        body: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            BrandedRefreshHeader(
              onRefresh: () async {
                // The page refreshes at once with what is saved. Finding the
                // position can take many seconds, so it must not hold the
                // spinner: it runs on its own and the page follows if the
                // user is somewhere else now.
                _reloadPrayerData();
                PrayerService.refreshLocation().then((ok) {
                  if (ok && mounted) _reloadPrayerData();
                });
                // Held until the times are read again, and for a moment at
                // least, so the pull is seen to do something.
                await Future.wait<Object?>([
                  ref.read(prayerTimesProvider.future).catchError((_) => null),
                  Future<void>.delayed(const Duration(milliseconds: 700)),
                ]);
              },
            ),
            HomeAppBar(
              currentTime: currentTime,
              dayName: dayName,
              todayDate: todayDate,
              hijriDate: hijriDate,
              remainingTime: remainingTime,
              nextPrayer: nextPrayer,
            ),
            ...settings.homeSections.map<Widget>((section) {
              switch (section) {
                case HomeSection.prayerTimes:
                  return SliverToBoxAdapter(
                    key: const ValueKey('prayerTimes'),
                    child: PrayerTimesCard(
                      prayerTimes: prayerTimes,
                      onRequestLocation: _getLocation,
                      isLocating: _locating,
                      locationButtonLabel: locationUnknown
                          ? context.l10n.locationSetMine
                          : null,
                    ),
                  );
                case HomeSection.habits:
                  return const SliverToBoxAdapter(
                    key: ValueKey('habits'),
                    child: HomeHabitsCard(),
                  );
                case HomeSection.inspiration:
                  return const InspirationCarousel(
                    key: ValueKey('inspiration'),
                  );
                case HomeSection.features:
                  return const HomeFeaturesGrid(key: ValueKey('features'));
                case HomeSection.dynamicSections:
                  return const HomeDynamicSections(
                    key: ValueKey('dynamicSections'),
                  );
                case HomeSection.shareCard:
                  return const ShareAppCard(key: ValueKey('shareCard'));
              }
            }).toList(),
            // Room for the system bar (the three buttons cover the end).
            SliverToBoxAdapter(
              child: SizedBox(height: MediaQuery.paddingOf(context).bottom),
            ),
          ],
        ),
      ),
    );
  }

  void _exitMethod(BuildContext context) {
    final now = DateTime.now();
    final backButtonHasNotBeenPressedOrSnackBarHasClosed =
        _lastPressedAt == null ||
        now.difference(_lastPressedAt!) > const Duration(seconds: 2);

    if (backButtonHasNotBeenPressedOrSnackBarHasClosed) {
      _lastPressedAt = now;
      showToast(text: context.l10n.pressAgainToExit);
    } else {
      SystemNavigator.pop();
    }
  }
}
