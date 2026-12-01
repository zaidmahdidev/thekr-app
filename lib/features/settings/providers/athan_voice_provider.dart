import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/core/services/notification_service.dart';
import 'package:thekr_app/features/settings/models/athan_voice.dart';

/// The muezzin the user chose for the athan.
class AthanVoiceNotifier extends StateNotifier<AthanVoice> {
  AthanVoiceNotifier({Future<void> Function()? reschedule})
    : _reschedule =
          reschedule ?? NotificationService.refreshScheduledNotifications,
      super(athanVoiceById(CacheHelper.getData(key: athanVoiceKey)));

  final Future<void> Function() _reschedule;

  /// Saves the choice and sets the athan alarms again with that voice.
  Future<void> select(AthanVoice voice) async {
    if (voice.id == state.id) return;
    state = voice;
    await CacheHelper.saveData(key: athanVoiceKey, value: voice.id);
    await _reschedule();
  }
}

final athanVoiceProvider =
    StateNotifierProvider<AthanVoiceNotifier, AthanVoice>(
      (ref) => AthanVoiceNotifier(),
    );
