import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_collections_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reciter_favorites_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tafsir_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_view_provider.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/core/services/notification_service.dart';
import 'package:thekr_app/core/utils/connectivity_utils.dart';
import 'package:thekr_app/core/utils/constants/app_constants.dart';
import 'package:thekr_app/features/account/providers/account_provider.dart';
import 'package:thekr_app/features/account/services/account_service.dart';
import 'package:thekr_app/features/azkar/providers/user_azkar_provider.dart';
import 'package:thekr_app/features/habit_tracker/providers/habit_tracker_provider.dart';
import 'package:thekr_app/features/hajj/providers/hajj_providers.dart';
import 'package:thekr_app/features/home/providers/prayer_provider.dart';
import 'package:thekr_app/features/misbaha/providers/misbaha_provider.dart';
import 'package:thekr_app/features/prayer_times/providers/prayer_calc_provider.dart';
import 'package:thekr_app/features/prayer_times/providers/prayer_times_providers.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_legacy_library.dart';
import 'package:thekr_app/features/radio/providers/radio_providers.dart';
import 'package:thekr_app/features/settings/providers/athan_voice_provider.dart';
import 'package:thekr_app/features/settings/providers/settings_provider.dart';
import 'package:thekr_app/features/settings/providers/share_card_style_provider.dart';
import 'package:thekr_app/features/umrah/providers/umrah_checklist_provider.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_legacy_migration.dart';
import '../services/cloud_sync_service.dart';
import '../services/snapshot_service.dart';
import '../services/sync_store.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_khatma_reminders.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_khatma_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_mistakes_provider.dart';

enum SyncPhase { idle, syncing, failed }

class SyncState {
  final SyncPhase phase;
  final DateTime? lastSyncAt;
  final bool autoSync;

  const SyncState({
    this.phase = SyncPhase.idle,
    this.lastSyncAt,
    this.autoSync = true,
  });

  bool get isSyncing => phase == SyncPhase.syncing;

  SyncState copyWith({
    SyncPhase? phase,
    DateTime? lastSyncAt,
    bool? autoSync,
  }) => SyncState(
    phase: phase ?? this.phase,
    lastSyncAt: lastSyncAt ?? this.lastSyncAt,
    autoSync: autoSync ?? this.autoSync,
  );
}

/// Keeps the phone and the account in step. The phone's own data is always the
/// working copy; the account is a backup that is merged in, never the source
/// the app reads from.
class SyncController extends StateNotifier<SyncState> {
  SyncController(this._ref) : super(_initial()) {
    // Syncs once when the user signs in, and once at start when already
    // signed in.
    _ref.listen(accountUserProvider, (prev, next) {
      final was = prev?.value?.uid;
      final now = next.value?.uid;
      if (now != null && now != was && state.autoSync) {
        syncNow();
      }
    }, fireImmediately: true);
  }

  final Ref _ref;
  bool _running = false;

  static const String _lastSyncKey = 'sync_last_at';
  static const String _autoKey = 'sync_auto';
  static const String _preRestoreKey = 'sync_pre_restore';

  /// Automatic syncs are spaced out so opening and closing the app quickly
  /// does not write to the account each time.
  static const Duration autoInterval = Duration(minutes: 3);

  /// Without internet Firestore does not fail, it waits. The sync gives up
  /// after this long, so the screen never says "saving" for ever.
  static const Duration networkTimeout = Duration(seconds: 20);

  static SyncState _initial() {
    final last = CacheHelper.getData(key: _lastSyncKey);
    final auto = CacheHelper.getData(key: _autoKey);
    return SyncState(
      lastSyncAt: last is int
          ? DateTime.fromMillisecondsSinceEpoch(last)
          : null,
      autoSync: auto is bool ? auto : true,
    );
  }

  void setAutoSync(bool value) {
    CacheHelper.saveData(key: _autoKey, value: value);
    state = state.copyWith(autoSync: value);
    if (value) syncNow();
  }

  /// Called when the app goes to the background or comes back.
  Future<void> syncIfDue() async {
    if (!state.autoSync) return;
    final last = state.lastSyncAt;
    if (last != null && DateTime.now().difference(last) < autoInterval) return;
    await syncNow();
  }

  /// True when [error] only means there is no (working) internet right now.
  /// That is not a failure of the backup: the card keeps showing the date of
  /// the last one, and the next sync with a connection catches up.
  @visibleForTesting
  static bool isOfflineError(Object error) {
    if (error is TimeoutException || error is SocketException) return true;
    if (error is FirebaseException) {
      return const {
        'unavailable',
        'deadline-exceeded',
        'network-request-failed',
      }.contains(error.code);
    }
    return false;
  }

  Future<void> syncNow() async {
    final user = AccountService.instance.currentUser;
    if (user == null || _running) return;
    _running = true;
    try {
      // Without a connection there is nothing to try, so no "saving..." and no
      // "failed": the last backup's date stays on the card.
      if (!await ConnectivityUtils.hasInternet()) {
        state = state.copyWith(phase: SyncPhase.idle);
        return;
      }
      await _sync(user);
    } finally {
      _running = false;
    }
  }

  Future<void> _sync(User user) async {
    state = state.copyWith(phase: SyncPhase.syncing);

    try {
      const store = CacheSyncStore();
      final service = SnapshotService(store, SyncMeta(store));
      final cloud = CloudSyncService();

      final bookmarksBefore = MushafLegacyLibrary.bookmarksForSync();
      final local = service.build(bookmarks: bookmarksBefore);
      final remote = await cloud.download(user.uid).timeout(networkTimeout);

      final merged = remote == null
          ? local
          : service.mergeWith(remote, bookmarks: bookmarksBefore);

      if (remote != null) {
        // A copy of what the phone had, in case a merge is not what the user
        // wanted. Kept locally only.
        await store.write(_preRestoreKey, json.encode(local.toJson()));
      }

      final result = await service.apply(merged);
      final bookmarkKeysBefore = {for (final b in bookmarksBefore) b.key};
      if (!_sameKeys(bookmarkKeysBefore, merged.bookmarks.keys.toSet())) {
        MushafLegacyLibrary.loadSyncedBookmarks(merged.bookmarks.values);
      }
      await MushafLegacyMigration.run();

      await cloud.upload(user.uid, merged).timeout(networkTimeout);
      // The readable profile is a nice-to-have: failing to write it must not
      // fail the backup that already succeeded.
      try {
        await cloud
            .saveProfile(
              user,
              location: merged.location,
              appVersion: AppConstants.appVersion,
            )
            .timeout(networkTimeout);
      } catch (_) {}

      final now = DateTime.now();
      await CacheHelper.saveData(
        key: _lastSyncKey,
        value: now.millisecondsSinceEpoch,
      );
      if (!result.isEmpty) _refreshApp();
      state = state.copyWith(phase: SyncPhase.idle, lastSyncAt: now);
    } catch (error) {
      // A connection that dropped, or never worked (Wi-Fi without internet), is
      // not a failure to report.
      state = state.copyWith(
        phase: isOfflineError(error) ? SyncPhase.idle : SyncPhase.failed,
      );
    }
  }

  bool _sameKeys(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  /// Makes what is on screen follow the data that was just restored.
  void _refreshApp() {
    _ref.invalidate(settingsProvider);
    _ref.invalidate(userAzkarProvider);
    _ref.invalidate(habitTrackerProvider);
    _ref.invalidate(misbahaProvider);
    _ref.invalidate(radioFavoritesProvider);
    _ref.invalidate(umrahChecklistProvider);
    _ref.invalidate(hajjChecklistProvider);
    _ref.invalidate(shareCardStyleProvider);
    // The new Quran reader reads these keys when its providers start.
    _ref.invalidate(mushafCollectionsProvider);
    _ref.invalidate(mushafKhatmaProvider);
    MushafKhatmaReminders.sync(MushafKhatmaNotifier.stored());
    _ref.invalidate(mushafNotesProvider);
    _ref.invalidate(mushafSettingsProvider);
    _ref.invalidate(mushafShelfProvider);
    _ref.invalidate(mushafReciterFavoritesProvider);
    _ref.invalidate(mushafMistakesProvider);
    _ref.invalidate(mushafShowMistakesProvider);
    _ref.invalidate(mushafTafsirFontsProvider);
    _ref.invalidate(mushafDisplayModeProvider);
    _ref.invalidate(prayerCalcProvider);
    _ref.invalidate(athanVoiceProvider);
    _ref.invalidate(prayerTimesProvider);
    _ref.invalidate(tomorrowPrayerTimesProvider);
    _ref.invalidate(prayerLocationProvider);
    // Restored reminder times need new alarms.
    NotificationService.refreshScheduledNotifications();
  }

  /// Deletes the account's stored backup, then the account itself.
  Future<bool> deleteAccount() async {
    final user = AccountService.instance.currentUser;
    if (user == null) return false;
    try {
      await CloudSyncService().deleteAll(user.uid);
    } catch (_) {
      return false;
    }
    return AccountService.instance.deleteAccount();
  }
}

final syncControllerProvider = StateNotifierProvider<SyncController, SyncState>(
  SyncController.new,
);
