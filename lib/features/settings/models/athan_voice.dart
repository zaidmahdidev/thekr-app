import 'package:thekr_app/core/localization/app_language.dart';

/// A muezzin's recording the athan notification can use.
///
/// To add a voice: put the file in `android/app/src/main/res/raw/` (lowercase
/// letters, digits and underscores only, e.g. `athan_makkah.mp3`) and add a line
/// to [athanVoices]. Nothing else needs changing.
class AthanVoice {
  const AthanVoice({
    required this.id,
    required this.name,
    required this.rawName,
  });

  /// Saved with the user's settings and in the backup. Never change it.
  final String id;

  /// The name in Arabic.
  final String name;

  /// The name in the app's language.
  String get label =>
      AppLanguage.isArabic ? name : (_latinNames[id] ?? name);

  /// The file name in `res/raw`, without the extension.
  final String rawName;

  /// On iPhone the same voice is a short clip (iOS cuts a notification sound
  /// after 30 seconds) in `ios/Runner`, with the same name.
  String get iosSound => '$rawName.caf';

  /// A notification channel's sound cannot be changed once it exists, so every
  /// voice has a channel of its own. The first voice keeps the channel the app
  /// has always used.
  String get channelId =>
      id == athanVoices.first.id ? 'athan_channel' : 'athan_channel_$id';
}

/// The voices' names in Latin letters, for the other languages.
const Map<String, String> _latinNames = {
  'default': 'Islam Sobhi',
  'makkah': 'Masjid al-Haram',
  'alaqsa': 'Al-Aqsa Mosque',
  'egypt': 'Egyptian adhan',
  'mishari': 'Mishary Alafasy',
  'abdulbasit': 'Abdul Basit Abdul Samad',
  'qatami': 'Nasser Al-Qatami',
  'ghamdi': 'Saad Al-Ghamdi',
  'nufais': 'Ahmad Al-Nufais',
  'hussary': 'Mahmoud Khalil Al-Husary',
  'minshawi': 'Muhammad Siddiq Al-Minshawi',
  'suraihi': 'Abdul Majeed Al-Suraihi',
};

/// The key the choice is saved under.
const String athanVoiceKey = 'athan_voice';

/// The voices to choose from. The first one is the default.
const List<AthanVoice> athanVoices = [
  // The recording the app has always used is Islam Sobhy's: it keeps the old id
  // (and so the old channel), so nothing changes for people who never chose.
  AthanVoice(id: 'default', name: 'إسلام صبحي', rawName: 'athan'),
  AthanVoice(id: 'makkah', name: 'الحرم المكي', rawName: 'athan_makkah'),
  AthanVoice(id: 'alaqsa', name: 'المسجد الأقصى', rawName: 'athan_alaqsa'),
  AthanVoice(id: 'egypt', name: 'الأذان المصري', rawName: 'athan_egypt'),
  AthanVoice(id: 'mishari', name: 'مشاري العفاسي', rawName: 'athan_mishari'),
  AthanVoice(
    id: 'abdulbasit',
    name: 'عبد الباسط عبد الصمد',
    rawName: 'athan_abdulbasit',
  ),
  AthanVoice(id: 'qatami', name: 'ناصر القطامي', rawName: 'athan_qatami'),
  AthanVoice(id: 'ghamdi', name: 'سعد الغامدي', rawName: 'athan_ghamdi'),
  AthanVoice(id: 'nufais', name: 'أحمد النفيس', rawName: 'athan_nufais'),
  AthanVoice(
    id: 'hussary',
    name: 'محمود خليل الحصري',
    rawName: 'athan_hussary',
  ),
  AthanVoice(
    id: 'minshawi',
    name: 'محمد صديق المنشاوي',
    rawName: 'athan_minshawi',
  ),
  AthanVoice(
    id: 'suraihi',
    name: 'عبد المجيد السريحي',
    rawName: 'athan_suraihi',
  ),
];

/// The voice saved as [id], or the default one when there is none (or the voice
/// is no longer in the app).
AthanVoice athanVoiceById(Object? id) => athanVoices.firstWhere(
  (voice) => voice.id == id,
  orElse: () => athanVoices.first,
);
