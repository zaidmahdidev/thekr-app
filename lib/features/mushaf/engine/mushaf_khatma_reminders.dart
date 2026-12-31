import 'package:flutter/material.dart';
import 'package:thekr_app/core/services/notification_service.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_khatma.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// The daily reminders of the khatmas: one per khatma that asks for it, at
/// its own id (200-299), opening the reader on that day's portion.
class MushafKhatmaReminders {
  MushafKhatmaReminders._();

  static const firstId = 200;
  static const lastId = 299;

  /// Payload of a khatma's reminder.
  static String payloadOf(String id) => 'khatma:$id';

  /// Brings the scheduled reminders in line with [khatmas].
  static Future<void> sync(List<MushafKhatma> khatmas) async {
    try {
      final wanted = <int>{};
      for (final k in khatmas) {
        final minutes = k.reminderMinutes;
        if (minutes == null || k.finished) continue;
        wanted.add(k.notificationId);
        await NotificationService.scheduleDailyReminder(
          id: k.notificationId,
          title: '📖 ${k.name}',
          body: AppLanguage.l10n.notifKhatmaBody,
          time: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
          payload: payloadOf(k.id),
        );
      }
      for (var id = firstId; id <= lastId; id++) {
        if (!wanted.contains(id)) await NotificationService.cancelReminder(id);
      }
    } catch (e) {
      debugPrint('MushafKhatmaReminders: $e');
    }
  }
}
