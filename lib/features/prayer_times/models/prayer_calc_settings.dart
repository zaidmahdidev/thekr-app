import 'package:thekr_app/core/localization/app_language.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/core/utils/enums/prayer_enum.dart';

/// How prayer times are calculated. These are the methods the `adhan` library
/// offers; the screens only use this enum, never the library. [detail] is the
/// angles it uses, shown under the name.
enum PrayerCalcMethod {
  ummAlQura,
  muslimWorldLeague,
  egyptian,
  karachi,
  northAmerica,
  dubai,
  kuwait,
  qatar,
  singapore,
  turkey,
  tehran,
  moonSighting;

  String get title => switch (this) {
    ummAlQura => AppLanguage.l10n.calcMethodUmmAlQura,
    muslimWorldLeague => AppLanguage.l10n.calcMethodMuslimWorldLeague,
    egyptian => AppLanguage.l10n.calcMethodEgyptian,
    karachi => AppLanguage.l10n.calcMethodKarachi,
    northAmerica => AppLanguage.l10n.calcMethodNorthAmerica,
    dubai => AppLanguage.l10n.calcMethodDubai,
    kuwait => AppLanguage.l10n.calcMethodKuwait,
    qatar => AppLanguage.l10n.calcMethodQatar,
    singapore => AppLanguage.l10n.calcMethodSingapore,
    turkey => AppLanguage.l10n.calcMethodTurkey,
    tehran => AppLanguage.l10n.calcMethodTehran,
    moonSighting => AppLanguage.l10n.calcMethodMoonSighting,
  };

  String get detail => switch (this) {
    ummAlQura => AppLanguage.l10n.calcMethodUmmAlQuraDetail,
    muslimWorldLeague => AppLanguage.l10n.calcMethodMuslimWorldLeagueDetail,
    egyptian => AppLanguage.l10n.calcMethodEgyptianDetail,
    karachi => AppLanguage.l10n.calcMethodKarachiDetail,
    northAmerica => AppLanguage.l10n.calcMethodNorthAmericaDetail,
    dubai => AppLanguage.l10n.calcMethodDubaiDetail,
    kuwait => AppLanguage.l10n.calcMethodKuwaitDetail,
    qatar => AppLanguage.l10n.calcMethodQatarDetail,
    singapore => AppLanguage.l10n.calcMethodSingaporeDetail,
    turkey => AppLanguage.l10n.calcMethodTurkeyDetail,
    tehran => AppLanguage.l10n.calcMethodTehranDetail,
    moonSighting => AppLanguage.l10n.calcMethodMoonSightingDetail,
  };
}

/// Which shadow length decides the start of Asr.
enum AsrMadhab {
  jumhur,
  hanafi;

  String get title => switch (this) {
    jumhur => AppLanguage.l10n.asrMadhabJumhur,
    hanafi => AppLanguage.l10n.asrMadhabHanafi,
  };

  String get detail => switch (this) {
    jumhur => AppLanguage.l10n.asrMadhabJumhurDetail,
    hanafi => AppLanguage.l10n.asrMadhabHanafiDetail,
  };
}

/// How Fajr and Isha are limited where the night is very short (far north).
enum HighLatitudeMode {
  middleOfNight,
  seventhOfNight,
  twilightAngle;

  String get title => switch (this) {
    middleOfNight => AppLanguage.l10n.highLatMiddleOfNight,
    seventhOfNight => AppLanguage.l10n.highLatSeventhOfNight,
    twilightAngle => AppLanguage.l10n.highLatTwilightAngle,
  };

  String get detail => switch (this) {
    middleOfNight => AppLanguage.l10n.highLatMiddleOfNightDetail,
    seventhOfNight => AppLanguage.l10n.highLatSeventhOfNightDetail,
    twilightAngle => AppLanguage.l10n.highLatTwilightAngleDetail,
  };
}

/// The user's choices for calculating prayer times. The defaults are exactly
/// what the app always used, so nobody's times change until they choose.
class PrayerCalcSettings {
  const PrayerCalcSettings({
    this.method = PrayerCalcMethod.ummAlQura,
    this.madhab = AsrMadhab.jumhur,
    this.highLatitude = HighLatitudeMode.middleOfNight,
    this.adjustments = const {},
    this.ramadanIsha = true,
  });

  final PrayerCalcMethod method;
  final AsrMadhab madhab;
  final HighLatitudeMode highLatitude;

  /// Minutes added to (or taken from) each prayer, to match a local mosque.
  final Map<AppPrayer, int> adjustments;

  /// Umm al-Qura only: Isha is 120 minutes after Maghrib in Ramadan instead of
  /// 90, as the official calendar says.
  final bool ramadanIsha;

  static const int maxAdjustment = 30;

  int adjustmentOf(AppPrayer prayer) => adjustments[prayer] ?? 0;

  bool get hasAdjustments => adjustments.values.any((m) => m != 0);

  /// True when everything is as the app was before this setting existed.
  bool get isDefault =>
      method == PrayerCalcMethod.ummAlQura &&
      madhab == AsrMadhab.jumhur &&
      highLatitude == HighLatitudeMode.middleOfNight &&
      !hasAdjustments &&
      ramadanIsha;

  PrayerCalcSettings copyWith({
    PrayerCalcMethod? method,
    AsrMadhab? madhab,
    HighLatitudeMode? highLatitude,
    Map<AppPrayer, int>? adjustments,
    bool? ramadanIsha,
  }) {
    return PrayerCalcSettings(
      method: method ?? this.method,
      madhab: madhab ?? this.madhab,
      highLatitude: highLatitude ?? this.highLatitude,
      adjustments: adjustments ?? this.adjustments,
      ramadanIsha: ramadanIsha ?? this.ramadanIsha,
    );
  }

  PrayerCalcSettings withAdjustment(AppPrayer prayer, int minutes) {
    final clamped = minutes.clamp(-maxAdjustment, maxAdjustment);
    return copyWith(adjustments: {...adjustments, prayer: clamped});
  }

  // ---------------------------------------------------------------- storage

  static const String methodKey = 'prayer_method';
  static const String madhabKey = 'prayer_madhab';
  static const String highLatitudeKey = 'prayer_high_lat';
  static const String ramadanIshaKey = 'prayer_ramadan_isha';
  static const String adjustmentPrefix = 'prayer_adj_';

  static String adjustmentKey(AppPrayer prayer) =>
      '$adjustmentPrefix${prayer.name}';

  /// Reads the saved choices; anything missing or unknown falls back to the
  /// default, so an old or damaged value never breaks the prayer times.
  static PrayerCalcSettings load() {
    T pick<T extends Enum>(List<T> values, String key, T fallback) {
      final saved = CacheHelper.getData(key: key);
      for (final value in values) {
        if (value.name == saved) return value;
      }
      return fallback;
    }

    final adjustments = <AppPrayer, int>{};
    for (final prayer in AppPrayer.values) {
      final saved = CacheHelper.getData(key: adjustmentKey(prayer));
      if (saved is int && saved != 0) {
        adjustments[prayer] = saved.clamp(-maxAdjustment, maxAdjustment);
      }
    }

    final ramadan = CacheHelper.getData(key: ramadanIshaKey);
    return PrayerCalcSettings(
      method: pick(PrayerCalcMethod.values, methodKey, PrayerCalcMethod.ummAlQura),
      madhab: pick(AsrMadhab.values, madhabKey, AsrMadhab.jumhur),
      highLatitude: pick(
        HighLatitudeMode.values,
        highLatitudeKey,
        HighLatitudeMode.middleOfNight,
      ),
      adjustments: adjustments,
      ramadanIsha: ramadan is bool ? ramadan : true,
    );
  }

  Future<void> save() async {
    await CacheHelper.saveData(key: methodKey, value: method.name);
    await CacheHelper.saveData(key: madhabKey, value: madhab.name);
    await CacheHelper.saveData(key: highLatitudeKey, value: highLatitude.name);
    await CacheHelper.saveData(key: ramadanIshaKey, value: ramadanIsha);
    for (final prayer in AppPrayer.values) {
      await CacheHelper.saveData(
        key: adjustmentKey(prayer),
        value: adjustmentOf(prayer),
      );
    }
  }
}
