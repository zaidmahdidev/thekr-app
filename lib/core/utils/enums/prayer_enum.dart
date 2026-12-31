import 'package:adhan/adhan.dart';
import 'package:thekr_app/core/localization/app_language.dart';

enum AppPrayer {
  fajr,
  sunrise,
  dhuhr,
  asr,
  maghrib,
  isha;

  String get label {
    switch (this) {
      case fajr:
        return AppLanguage.l10n.prayerFajr;
      case sunrise:
        return AppLanguage.l10n.prayerSunrise;
      case dhuhr:
        return AppLanguage.l10n.prayerDhuhr;
      case asr:
        return AppLanguage.l10n.prayerAsr;
      case maghrib:
        return AppLanguage.l10n.prayerMaghrib;
      case isha:
        return AppLanguage.l10n.prayerIsha;
    }
  }

  Prayer get adhanPrayer {
    switch (this) {
      case fajr:
        return Prayer.fajr;
      case sunrise:
        return Prayer.sunrise;
      case dhuhr:
        return Prayer.dhuhr;
      case asr:
        return Prayer.asr;
      case maghrib:
        return Prayer.maghrib;
      case isha:
        return Prayer.isha;
    }
  }

  static AppPrayer fromAdhan(Prayer prayer) {
    switch (prayer) {
      case Prayer.fajr:
        return fajr;
      case Prayer.sunrise:
        return sunrise;
      case Prayer.dhuhr:
        return dhuhr;
      case Prayer.asr:
        return asr;
      case Prayer.maghrib:
        return maghrib;
      case Prayer.isha:
        return isha;
      default:
        return fajr;
    }
  }
}
