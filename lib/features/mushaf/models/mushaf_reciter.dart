import 'package:thekr_app/core/localization/app_language.dart';

/// A reciter whose verse-by-verse recordings are on everyayah.com.
class MushafReciter {
  final String id;
  final String name;

  /// Recording style shown under the name ("مرتل", "مجود", "معلم"), in
  /// Arabic; [styleLabel] is in the app's language.
  final String style;

  /// Folder name on everyayah.com (each verse is `SSSAAA.mp3`).
  final String folder;

  const MushafReciter({
    required this.id,
    required this.name,
    required this.style,
    required this.folder,
  });

  /// The name in the app's language (Latin letters outside Arabic).
  String get displayName =>
      AppLanguage.isArabic ? name : (_latinNames[id] ?? name);

  /// The recording style in the app's language.
  String get styleLabel => switch (style) {
    'مرتل' => AppLanguage.l10n.reciterMurattal,
    'مجود' => AppLanguage.l10n.reciterMujawwad,
    'المصحف المعلم' => AppLanguage.l10n.reciterMuallim,
    _ => style,
  };

  static const Map<String, String> _latinNames = {
    'husary': 'Mahmoud Khalil Al-Husary',
    'husary_muallim': 'Mahmoud Khalil Al-Husary',
    'minshawy': 'Muhammad Siddiq Al-Minshawi',
    'minshawy_mujawwad': 'Muhammad Siddiq Al-Minshawi',
    'abdulbasit': 'Abdul Basit Abdul Samad',
    'abdulbasit_mujawwad': 'Abdul Basit Abdul Samad',
    'alafasy': 'Mishary Rashid Alafasy',
    'sudais': 'Abdul Rahman Al-Sudais',
    'shuraym': 'Saud Al-Shuraim',
    'muaiqly': 'Maher Al-Muaiqly',
    'dussary': 'Yasser Al-Dosari',
    'hudhaify': 'Ali Al-Hudhaifi',
    'qatami': 'Nasser Al-Qatami',
    'juhaynee': 'Abdullah Al-Juhany',
    'ayyoub': 'Muhammad Ayyub',
    'tablaway': 'Muhammad Al-Tablawi',
    'ghamadi': 'Saad Al-Ghamdi',
    'fares': 'Fares Abbad',
    'ali_jaber': 'Ali Jaber',
  };

  /// Recording of one verse.
  String urlOf(int surah, int ayah) {
    String p(int n) => n.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$folder/${p(surah)}${p(ayah)}.mp3';
  }

  /// Reciters offered in the reader. Every folder was checked to serve
  /// verse files.
  static const all = <MushafReciter>[
    MushafReciter(
      id: 'husary',
      name: 'محمود خليل الحصري',
      style: 'مرتل',
      folder: 'Husary_128kbps',
    ),
    MushafReciter(
      id: 'husary_muallim',
      name: 'محمود خليل الحصري',
      style: 'المصحف المعلم',
      folder: 'Husary_Muallim_128kbps',
    ),
    MushafReciter(
      id: 'minshawy',
      name: 'محمد صديق المنشاوي',
      style: 'مرتل',
      folder: 'Minshawy_Murattal_128kbps',
    ),
    MushafReciter(
      id: 'minshawy_mujawwad',
      name: 'محمد صديق المنشاوي',
      style: 'مجود',
      folder: 'Minshawy_Mujawwad_192kbps',
    ),
    MushafReciter(
      id: 'abdulbasit',
      name: 'عبد الباسط عبد الصمد',
      style: 'مرتل',
      folder: 'Abdul_Basit_Murattal_192kbps',
    ),
    MushafReciter(
      id: 'abdulbasit_mujawwad',
      name: 'عبد الباسط عبد الصمد',
      style: 'مجود',
      folder: 'Abdul_Basit_Mujawwad_128kbps',
    ),
    MushafReciter(
      id: 'alafasy',
      name: 'مشاري راشد العفاسي',
      style: 'مرتل',
      folder: 'Alafasy_128kbps',
    ),
    MushafReciter(
      id: 'sudais',
      name: 'عبد الرحمن السديس',
      style: 'مرتل',
      folder: 'Abdurrahmaan_As-Sudais_192kbps',
    ),
    MushafReciter(
      id: 'shuraym',
      name: 'سعود الشريم',
      style: 'مرتل',
      folder: 'Saood_ash-Shuraym_128kbps',
    ),
    MushafReciter(
      id: 'muaiqly',
      name: 'ماهر المعيقلي',
      style: 'مرتل',
      folder: 'MaherAlMuaiqly128kbps',
    ),
    MushafReciter(
      id: 'dussary',
      name: 'ياسر الدوسري',
      style: 'مرتل',
      folder: 'Yasser_Ad-Dussary_128kbps',
    ),
    MushafReciter(
      id: 'hudhaify',
      name: 'علي الحذيفي',
      style: 'مرتل',
      folder: 'Hudhaify_128kbps',
    ),
    MushafReciter(
      id: 'qatami',
      name: 'ناصر القطامي',
      style: 'مرتل',
      folder: 'Nasser_Alqatami_128kbps',
    ),
    MushafReciter(
      id: 'juhaynee',
      name: 'عبد الله الجهني',
      style: 'مرتل',
      folder: 'Abdullaah_3awwaad_Al-Juhaynee_128kbps',
    ),
    MushafReciter(
      id: 'ayyoub',
      name: 'محمد أيوب',
      style: 'مرتل',
      folder: 'Muhammad_Ayyoub_128kbps',
    ),
    MushafReciter(
      id: 'tablaway',
      name: 'محمد الطبلاوي',
      style: 'مرتل',
      folder: 'Mohammad_al_Tablaway_128kbps',
    ),
    MushafReciter(
      id: 'ghamadi',
      name: 'سعد الغامدي',
      style: 'مرتل',
      folder: 'Ghamadi_40kbps',
    ),
    MushafReciter(
      id: 'fares',
      name: 'فارس عباد',
      style: 'مرتل',
      folder: 'Fares_Abbad_64kbps',
    ),
    MushafReciter(
      id: 'ali_jaber',
      name: 'علي جابر',
      style: 'مرتل',
      folder: 'Ali_Jaber_64kbps',
    ),
  ];

  static MushafReciter byId(String? id) =>
      all.firstWhere((r) => r.id == id, orElse: () => all.first);
}
