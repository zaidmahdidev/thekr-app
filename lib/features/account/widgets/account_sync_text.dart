import 'package:intl/intl.dart';
import 'package:thekr_app/features/sync/providers/sync_controller.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// One line saying how the backup is doing, shared by the card and the sheet.
String accountSyncText(SyncState sync) {
  if (sync.isSyncing) return AppLanguage.l10n.syncSaving;
  if (sync.phase == SyncPhase.failed) return AppLanguage.l10n.syncFailed;
  final at = sync.lastSyncAt;
  if (at == null) return AppLanguage.l10n.syncNever;
  return AppLanguage.l10n.syncLast(AppDigits.latin(DateFormat(AppLanguage.l10n.syncDateFormat, AppLanguage.code).format(at)));
}
