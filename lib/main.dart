import 'dart:async';
import 'dart:io';

import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_library/quran.dart';
import 'package:thekr_app/core/services/app_media_session.dart';
import 'package:thekr_app/core/localization/app_language.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/core/services/notification_service.dart';
import 'package:thekr_app/features/sync/services/sync_rules.dart';
import 'package:thekr_app/features/sync/services/sync_store.dart';
import 'package:thekr_app/my_app.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:thekr_app/core/utils/constants/app_constants.dart';
import 'package:thekr_app/core/config/app_firebase_options.dart';
import 'package:thekr_app/core/services/remote_config_service.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_legacy_migration.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:thekr_app/features/mushaf/engine/mushaf_khatma_reminders.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_khatma_provider.dart';

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  try {
    await Firebase.initializeApp(options: appFirebaseOptions);

    // Debug runs (and their assertion errors) should not show up as crashes.
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      !kDebugMode,
    );

    FlutterError.onError = (errorDetails) {
      if (kDebugMode) FlutterError.presentError(errorDetails);
      // No internet is not a bug: a picture that could not be downloaded.
      if (_isNetworkError(errorDetails.exception)) return;
      // Errors reported by the framework (layout, images, ...) do not stop the
      // app, so they are recorded as non-fatal.
      FirebaseCrashlytics.instance.recordFlutterError(errorDetails);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      if (_isNetworkError(error)) return true;
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };

    // لا نستخدم await هنا لكي لا يتم تجميد شاشة البداية بسبب بطء الإنترنت
    RemoteConfigService().init();
    await AppConstants.init();
    await initializeDateFormatting('ar', null);
    await initializeDateFormatting('en', null);

    await CacheHelper.init();
    // Before anything else is saved: a first install is told apart by an
    // empty store.
    AppLanguage.init();
    // Records when each backed-up key changes, so a later sync can tell which
    // device has the newer value. Does nothing visible.
    await SyncMeta.install(
      SyncMeta(const CacheSyncStore()),
      SyncRules.needsStamp,
    );
    await NotificationService.initialize();

    // طلب الصلاحيات وجدولة الإشعارات لا ينبغي أن توقف التطبيق
    NotificationService.startupPermissions =
        NotificationService.requestPermissions();
    NotificationService.refreshScheduledNotifications();

    // A failure here must not skip what follows; the reader loads the
    // Quran data itself when opened.
    try {
      await QuranLibrary.init();
    } catch (e, stack) {
      debugPrint('QuranLibrary.init failed: $e');
      FirebaseCrashlytics.instance.recordError(e, stack);
    }
    // The playing notification shows only what the app plays.
    AppMediaSession.install();
    // Bookmarks and reading theme of the previous Quran reader.
    await MushafLegacyMigration.run();
    // Khatma reminders, as the stored khatmas ask.
    MushafKhatmaReminders.sync(MushafKhatmaNotifier.stored());

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  } catch (e, stack) {
    debugPrint("Error during initialization: $e");
    // Ensure we record the error even if Firebase hasn't finished initializing perfectly
    try {
      FirebaseCrashlytics.instance.recordError(e, stack, fatal: true);
    } catch (_) {}
  } finally {
    runApp(
      ProviderScope(
        child: DevicePreview(
          enabled: !kReleaseMode,
          builder: (context) => const MyApp(),
        ),
      ),
    );

    // Always remove splash screen after the app is ready or even if it fails
    FlutterNativeSplash.remove();
  }
}

/// True for failures caused by a missing or unstable connection.
bool _isNetworkError(Object error) =>
    error is SocketException ||
    error is HttpException ||
    error is HandshakeException ||
    error is TimeoutException ||
    error is NetworkImageLoadException;
