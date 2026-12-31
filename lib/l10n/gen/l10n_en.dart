// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Thekr';

  @override
  String get timeAm => 'AM';

  @override
  String get timePm => 'PM';

  @override
  String get themeEmerald => 'Emerald (default)';

  @override
  String get themeDesert => 'Warm desert';

  @override
  String get themeForest => 'Calm olive';

  @override
  String get settingsMorningOn => 'Morning adhkar reminder turned on';

  @override
  String get settingsMorningOff => 'Morning adhkar reminder turned off';

  @override
  String get settingsEveningOn => 'Evening adhkar reminder turned on';

  @override
  String get settingsEveningOff => 'Evening adhkar reminder turned off';

  @override
  String get settingsKahfOn => 'Surah Al-Kahf reminder turned on';

  @override
  String get settingsKahfOff => 'Surah Al-Kahf reminder turned off';

  @override
  String get settingsWirdOn => 'Daily wird reminder turned on';

  @override
  String get settingsWirdOff => 'Daily wird reminder turned off';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLookSection => 'Look & personalization';

  @override
  String get settingsDarkMode => 'Dark mode';

  @override
  String get commonOn => 'On';

  @override
  String get commonOff => 'Off';

  @override
  String get settingsAppColors => 'App colors';

  @override
  String get settingsReadingFontSize => 'Reading font size';

  @override
  String settingsFontPoints(int size) {
    return '$size pt';
  }

  @override
  String get settingsHomeLayout => 'Home screen layout';

  @override
  String get settingsHomeLayoutHint =>
      'Choose where each section appears on the home screen';

  @override
  String get settingsShareCard => 'Share card';

  @override
  String get settingsShareCardHint =>
      'Customize the look and content of the share card';

  @override
  String get settingsMyAdhkar => 'My adhkar';

  @override
  String get settingsMyAdhkarHint => 'Add your own adhkar and share them';

  @override
  String get settingsAlertsSection => 'Reminders & adhan';

  @override
  String get settingsPrayerAlerts => 'Prayer alerts';

  @override
  String get settingsPrayerAlertsHint =>
      'Set the adhan alert for each prayer and choose the muezzin\'s voice.';

  @override
  String get duroodTitle => 'Salawat reminder';

  @override
  String get reminderOff => 'Reminder off';

  @override
  String get duroodHalfHour => 'Every half hour';

  @override
  String get duroodHour => 'Every hour';

  @override
  String get duroodFriday => 'Fridays only';

  @override
  String get duroodDaily => 'Once a day';

  @override
  String duroodEveryHours(int hours) {
    return 'Every $hours hours';
  }

  @override
  String get morningAdhkar => 'Morning adhkar';

  @override
  String get reminderDaily => 'Daily reminder';

  @override
  String get eveningAdhkar => 'Evening adhkar';

  @override
  String get settingsWirdReminder => 'Daily wird reminder';

  @override
  String get settingsKahfReminder => 'Surah Al-Kahf reminder';

  @override
  String get settingsKahfWhen => 'Every Friday morning';

  @override
  String get settingsSupportSection => 'Support & info';

  @override
  String get settingsRate => 'Rate the app';

  @override
  String get settingsContact => 'Contact us';

  @override
  String get settingsContactMessage =>
      'Assalamu alaikum, I have a question about the Thekr app';

  @override
  String get settingsPrivacy => 'Privacy policy';

  @override
  String get settingsShareApp => 'Share the app';

  @override
  String get settingsMadeBy => 'Made with ❤️ by';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get themeEmeraldHint => 'Emerald elegance with bright gold touches';

  @override
  String get themeDesertHint => 'The warmth of desert colors and golden sand';

  @override
  String get themeForestHint => 'The calm of nature in olive tones';

  @override
  String get themePickHint => 'Choose the color style you like for the app';

  @override
  String get commonClose => 'Close';

  @override
  String get prayerTimes => 'Prayer times';

  @override
  String get homeDailyInspiration => 'Daily inspiration';

  @override
  String get homeMainServices => 'Main services';

  @override
  String get homeTodayPrayers => 'Your prayers today';

  @override
  String get homeDynamicSections => 'More sections (Friday/fasting)';

  @override
  String get shareTheApp => 'Share the app';

  @override
  String get templateClassic => 'Calm classic';

  @override
  String get templateLuxury => 'Dark luxury';

  @override
  String get templateSpiritual => 'Modern spiritual';

  @override
  String get templateEmerald => 'Emerald';

  @override
  String get templateDawn => 'Dawn';

  @override
  String get templateMinimal => 'Minimal';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get ratioSquare => 'Square';

  @override
  String get ratioPortrait => 'Portrait';

  @override
  String get ratioStory => 'Story';

  @override
  String get homeLayoutSave => 'Save order';

  @override
  String get commonDefault => 'Default';

  @override
  String get homeLayoutHint =>
      'Drag the sections into the order you like; the home screen will follow it.';

  @override
  String get shareTabText => 'Text';

  @override
  String get shareTabTemplate => 'Template';

  @override
  String get shareTabFormat => 'Format';

  @override
  String get shareDefaultSource => 'Surah Al-Baqarah - Ayah 152';

  @override
  String get shareWriteFirst => 'Please write some text first';

  @override
  String get textCopied => 'Text copied';

  @override
  String get shareWriteHere => 'Write your text here...';

  @override
  String get copyText => 'Copy text';

  @override
  String get shareAsText => 'Share as text';

  @override
  String get shareAsImage => 'Share as image';

  @override
  String get shareScanQr => 'Scan the code to get the app';

  @override
  String get shareAppHint =>
      'Copy the link or share it on social apps to spread the good';

  @override
  String get shareAppNow => 'Share the app now';

  @override
  String get copyLink => 'Copy link';

  @override
  String get shareLinkCopied => 'App link copied';

  @override
  String get athanVoice => 'Muezzin\'s voice';

  @override
  String get athanVoiceHint => 'Tap ▶ to listen, and tap a row to choose it.';

  @override
  String get commonSelected => 'Selected';

  @override
  String get commonStop => 'Stop';

  @override
  String get commonListen => 'Listen';

  @override
  String get duroodHint =>
      'Choose how often you would like to be reminded; reminders arrive even when the app is closed.';

  @override
  String get duroodThreeHours => 'Every 3 hours';

  @override
  String get duroodSixHours => 'Every 6 hours';

  @override
  String get duroodStop => 'Turn off the reminder';

  @override
  String fontDefaultValue(int size) {
    return 'Default ($size)';
  }

  @override
  String get commonDone => 'Done';

  @override
  String get shareImageShape => 'Image shape';

  @override
  String get fontSize => 'Font size';

  @override
  String get shareShowSignature => 'Show the app signature';

  @override
  String surahAyahRef(Object surah, Object ayah) {
    return 'Surah $surah - Ayah $ayah';
  }

  @override
  String get shareRandomAyah => 'Random ayah';

  @override
  String get shareHadith => 'Hadith';

  @override
  String get shareDhikr => 'Dhikr';

  @override
  String get shareTextHint => 'Write an ayah, a hadith or a reflection...';

  @override
  String get shareSourceHint =>
      'Source (optional), e.g. Surah Al-Baqarah - Ayah 152';

  @override
  String get accountUnavailable =>
      'The service is not available now, try again later';

  @override
  String get accountSignInFailed =>
      'Could not sign in. Check your internet and try again';

  @override
  String get accountMine => 'My account';

  @override
  String get accountSaveData => 'Save your data';

  @override
  String get accountSaveDataHint =>
      'Optional. Your adhkar and progress stay with you on any device';

  @override
  String get accountWelcome => 'Welcome';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutMessage =>
      'Your data stays saved on this device, and you can sign in again at any time.';

  @override
  String get accountDelete => 'Delete my account and data';

  @override
  String get accountDeleteConfirm => 'Delete account';

  @override
  String get accountDeleteMessage =>
      'Your account and its cloud backup will be deleted for good; your data stays on this device. This cannot be undone.';

  @override
  String get accountDeleted => 'Your account and cloud data were deleted';

  @override
  String get accountDeleteFailed => 'Could not delete the account, try again';

  @override
  String get accountBackup => 'Backup';

  @override
  String get accountBackupNow => 'Back up now';

  @override
  String get accountAutoBackup => 'Automatic backup';

  @override
  String get accountAutoBackupOn => 'When the app is opened and left';

  @override
  String get accountAutoBackupOff => 'Off, back up by hand when needed';

  @override
  String get accountSignOutHint => 'Your data stays on this device';

  @override
  String get accountDeleteHint =>
      'Deletes the account and the cloud backup for good';

  @override
  String get syncSaving => 'Saving…';

  @override
  String get syncFailed => 'Sync failed, we will try again later';

  @override
  String get syncNever => 'No backup yet';

  @override
  String syncLast(String time) {
    return 'Last backup: $time';
  }

  @override
  String get syncDateFormat => 'MMM d, h:mm a';

  @override
  String get accountGoogleSignIn => 'Sign in with Google';

  @override
  String get settingsLanguage => 'Language · اللغة';

  @override
  String get notifMorningTitle => '🌅 Morning adhkar';

  @override
  String get notifMorningBody =>
      'Time for the morning adhkar; start your day remembering Allah';

  @override
  String get notifEveningTitle => '🌙 Evening adhkar';

  @override
  String get notifEveningBody =>
      'Time for the evening adhkar; end your day remembering Allah';

  @override
  String get notifKahfTitle => '📖 Surah Al-Kahf';

  @override
  String get notifKahfBody =>
      'It is Friday: don\'t forget to read Surah Al-Kahf, a light from one Friday to the next';

  @override
  String get notifWirdTitle => '📖 Daily wird';

  @override
  String get notifWirdBody =>
      'A reminder to read your daily portion of the Quran; keep a share of the Book of Allah';

  @override
  String notifPrayerTitle(String prayer) {
    return '$prayer prayer';
  }

  @override
  String notifPrayerBody(String prayer) {
    return 'It is now time for $prayer prayer';
  }

  @override
  String get notifDuroodBody => 'Send blessings upon the Prophet ﷺ';

  @override
  String shareSignatureCustom(String app) {
    return 'A personal dhikr via the $app app';
  }

  @override
  String shareSignature(String app) {
    return 'Shared from the \"$app\" app';
  }

  @override
  String shareSubject(String app) {
    return 'Shared from $app';
  }

  @override
  String get shareError => 'Something went wrong while sharing';

  @override
  String cardSignatureCustom(String app) {
    return 'Personal text by the $app app';
  }

  @override
  String cardSignature(String app) {
    return 'By the $app app';
  }

  @override
  String get appNameShort => 'Thekr';

  @override
  String shareAppMessage(String url) {
    return 'Get the \"Thekr\" app now, your companion for adhkar and worship:\n$url';
  }

  @override
  String get developerName => 'Eng. Zaid Mahdi';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonNew => 'New';

  @override
  String get shareAsTextHint => 'Copy the text or share it directly';

  @override
  String get shareAsImageHint => 'Create a polished image';

  @override
  String get shareOptions => 'Share options';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonShare => 'Share';

  @override
  String get readMore => 'Read more';

  @override
  String get readLess => ' Read less';

  @override
  String get thikrDone => 'Done, praise be to Allah';

  @override
  String ofTotal(Object total) {
    return 'of $total';
  }

  @override
  String get calcTitle => 'Prayer time calculation';

  @override
  String get calcMethod => 'Calculation method';

  @override
  String get calcRamadanIsha => 'Isha 120 minutes after Maghrib in Ramadan';

  @override
  String get calcRamadanIshaHint =>
      'In Ramadan, Isha is two hours after Maghrib, as in the official calendar';

  @override
  String get calcAsr => 'Asr time';

  @override
  String get calcAdjust => 'Adjust by minutes';

  @override
  String get calcAdjustHint =>
      'To match your mosque, move a time a few minutes earlier or later.';

  @override
  String get calcHighLat => 'Far-north regions';

  @override
  String get calcHighLatHint =>
      'For countries where summer nights are so short that Fajr or Isha disappear.';

  @override
  String get locationPermissionHint =>
      'Please allow location access in the phone settings';

  @override
  String get athanSettings => 'Adhan settings';

  @override
  String get adjustEarlier => 'One minute earlier';

  @override
  String get adjustLater => 'One minute later';

  @override
  String get calcCustom => 'Custom settings';

  @override
  String get commonReset => 'Reset';

  @override
  String get locationUnset =>
      'Your location is not set yet. Turn on location to see your city\'s times.';

  @override
  String get locationOffSaved =>
      'Location is off; times follow the last location saved on your phone.';

  @override
  String get locationTurnOn => 'Turn on location';

  @override
  String hijriMonthYear(String month, Object year) {
    return '$month $year AH';
  }

  @override
  String hijriTwoMonths(String from, String to, Object year) {
    return '$from - $to $year AH';
  }

  @override
  String hijriTwoYears(String from, Object fromYear, String to, Object toYear) {
    return '$from $fromYear - $to $toYear AH';
  }

  @override
  String get monthPrevious => 'Previous month';

  @override
  String gregorianMonthYear(String month, Object year) {
    return '$month $year';
  }

  @override
  String get monthNext => 'Next month';

  @override
  String get backToToday => 'Back to today';

  @override
  String get gregorian => 'Gregorian';

  @override
  String get hijri => 'Hijri';

  @override
  String get qiblaTitle => 'Qibla direction';

  @override
  String get commonRetry => 'Try again';

  @override
  String get locationDenied => 'Location permission was denied';

  @override
  String get locationMustEnable => 'Location service must be turned on';

  @override
  String get locationPleaseEnable => 'Please turn on the location service';

  @override
  String get qiblaError =>
      'Could not find the direction; check location and compass';

  @override
  String get qiblaFacing => 'You are facing the Qibla';

  @override
  String get qiblaTurn => 'Turn your phone toward the Kaaba';

  @override
  String qiblaFromNorth(String degrees) {
    return '$degrees° from north';
  }

  @override
  String get qiblaCalibrate =>
      'The compass is not accurate; move your phone in a figure 8 to calibrate it';

  @override
  String get misbahaWriteFirst => 'Write the dhikr first';

  @override
  String misbahaLimit(int max) {
    return 'You reached the limit ($max adhkar); delete one first';
  }

  @override
  String get misbahaExists => 'This dhikr is already there';

  @override
  String get misbahaResetTitle => 'Reset counter';

  @override
  String get misbahaResetMessage => 'Reset the counter of this dhikr?';

  @override
  String get misbahaReset => 'Reset';

  @override
  String misbahaCompleted(String count) {
    return 'You completed $count tasbih';
  }

  @override
  String get misbahaTitle => 'Tasbih counter';

  @override
  String misbahaTarget(String count) {
    return 'Target $count';
  }

  @override
  String get misbahaNoTarget => 'No target';

  @override
  String get misbahaRoundTarget => 'Round target';

  @override
  String get misbahaAdd => 'Add dhikr';

  @override
  String get misbahaAddHint => 'e.g. Allahumma salli ala Muhammad';

  @override
  String get commonAdd => 'Add';

  @override
  String get misbahaTasbih => 'tasbih';

  @override
  String get misbahaDeleteTitle => 'Delete dhikr';

  @override
  String misbahaDeleteMessage(String dhikr) {
    return 'Delete «$dhikr» and its counter?';
  }

  @override
  String get commonDelete => 'Delete';

  @override
  String get misbahaPick => 'Choose a dhikr';

  @override
  String get misbahaAddCustom => 'Add your own dhikr';

  @override
  String get misbahaLimitShort => 'Limit reached';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonCopied => 'Copied';

  @override
  String get calcMethodUmmAlQura => 'Umm Al-Qura (Makkah)';

  @override
  String get calcMethodUmmAlQuraDetail =>
      'Fajr 18.5°, Isha 90 minutes after Maghrib';

  @override
  String get calcMethodMuslimWorldLeague => 'Muslim World League';

  @override
  String get calcMethodMuslimWorldLeagueDetail => 'Fajr 18°, Isha 17°';

  @override
  String get calcMethodEgyptian => 'Egyptian General Authority of Survey';

  @override
  String get calcMethodEgyptianDetail => 'Fajr 19.5°, Isha 17.5°';

  @override
  String get calcMethodKarachi => 'University of Islamic Sciences, Karachi';

  @override
  String get calcMethodKarachiDetail => 'Fajr 18°, Isha 18°';

  @override
  String get calcMethodNorthAmerica => 'North America (ISNA)';

  @override
  String get calcMethodNorthAmericaDetail => 'Fajr 15°, Isha 15°';

  @override
  String get calcMethodDubai => 'Dubai';

  @override
  String get calcMethodDubaiDetail => 'Fajr 18.2°, Isha 18.2°';

  @override
  String get calcMethodKuwait => 'Kuwait';

  @override
  String get calcMethodKuwaitDetail => 'Fajr 18°, Isha 17.5°';

  @override
  String get calcMethodQatar => 'Qatar';

  @override
  String get calcMethodQatarDetail => 'Fajr 18°, Isha 90 minutes after Maghrib';

  @override
  String get calcMethodSingapore => 'Singapore';

  @override
  String get calcMethodSingaporeDetail => 'Fajr 20°, Isha 18°';

  @override
  String get calcMethodTurkey => 'Turkey (Diyanet)';

  @override
  String get calcMethodTurkeyDetail => 'Fajr 18°, Isha 17°';

  @override
  String get calcMethodTehran => 'Tehran (Institute of Geophysics)';

  @override
  String get calcMethodTehranDetail => 'Fajr 17.7°, Isha 14°, Maghrib 4.5°';

  @override
  String get calcMethodMoonSighting => 'Moonsighting Committee';

  @override
  String get calcMethodMoonSightingDetail => 'Fajr 18°, Isha 18°';

  @override
  String get asrMadhabJumhur => 'Majority (Shafi\'i, Maliki, Hanbali)';

  @override
  String get asrMadhabJumhurDetail => 'An object\'s shadow equals its length';

  @override
  String get asrMadhabHanafi => 'Hanafi';

  @override
  String get asrMadhabHanafiDetail =>
      'An object\'s shadow is twice its length, so Asr is later';

  @override
  String get highLatMiddleOfNight => 'Middle of the night';

  @override
  String get highLatMiddleOfNightDetail => 'Fajr and Isha never pass midnight';

  @override
  String get highLatSeventhOfNight => 'Seventh of the night';

  @override
  String get highLatSeventhOfNightDetail =>
      'Set by a seventh of the night from its start and end';

  @override
  String get highLatTwilightAngle => 'Twilight angle';

  @override
  String get highLatTwilightAngleDetail =>
      'The angle\'s share of 60° of the night';

  @override
  String get beadWood => 'Wood';

  @override
  String get beadAmber => 'Amber';

  @override
  String get beadEmerald => 'Emerald';

  @override
  String get beadRuby => 'Ruby';

  @override
  String get beadOnyx => 'Black onyx';

  @override
  String get beadSilver => 'Silver';

  @override
  String get ayahOfDay => 'Ayah of the day';

  @override
  String get hadithOfDay => 'Hadith of the day';

  @override
  String get dhikrOfDay => 'Dhikr of the day';

  @override
  String get locationFailed =>
      'Could not find your location. Make sure location is on and try again';

  @override
  String homeRemaining(String time, String prayer) {
    return '$time until $prayer';
  }

  @override
  String gregorianDate(int day, String month, int year) {
    return '$day $month $year';
  }

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year AH';
  }

  @override
  String get locationSetMine => 'Set my location';

  @override
  String get pressAgainToExit => 'Press again to exit';

  @override
  String get fridaySunan => 'Sunnahs of Friday';

  @override
  String get fridayLight => 'A light from one Friday to the next';

  @override
  String get fridayKahf => 'Reading Surah Al-Kahf';

  @override
  String get fridaySalawat => 'Sending abundant salawat upon the Prophet ﷺ';

  @override
  String get fridayGhusl => 'Ghusl and perfume';

  @override
  String get fridayHour => 'The hour of answered prayer';

  @override
  String get monday => 'Monday';

  @override
  String get thursday => 'Thursday';

  @override
  String get fastTomorrow => 'Fasting tomorrow';

  @override
  String fastDay(String day) {
    return 'Fasting on $day';
  }

  @override
  String get fastHadith =>
      'The Prophet ﷺ said: \"Deeds are presented on Monday and Thursday, and I love that my deeds be presented while I am fasting.\"';

  @override
  String get featureQuran => 'The Holy Quran';

  @override
  String get featureAdhkar => 'Adhkar';

  @override
  String get featureHisn => 'Hisn al-Muslim';

  @override
  String get featureNawawi => '40 Hadith';

  @override
  String get featureNames => 'Names of Allah';

  @override
  String get featureQibla => 'Qibla';

  @override
  String get featureProphets => 'Prophets\' stories';

  @override
  String get featureMisbaha => 'Tasbih counter';

  @override
  String get featureLive => 'Live stream';

  @override
  String get featureRadio => 'Radio';

  @override
  String get featureUmrah => 'Umrah guide';

  @override
  String get featureCalendar => 'Islamic calendar';

  @override
  String get featureTracker => 'Worship tracker';

  @override
  String get comingSoon => 'Coming soon, in sha Allah';

  @override
  String get habitsAllDone => 'You prayed them all, may Allah accept';

  @override
  String get habitsLog => 'Log';

  @override
  String xOfY(String done, String total) {
    return '$done of $total';
  }

  @override
  String sourceWithPage(String source, Object page) {
    return '$source - page $page';
  }

  @override
  String get locationAllow => 'Allow location';

  @override
  String get shareCardTitle => 'Whoever guides to good is like its doer';

  @override
  String get shareCardHint =>
      'Share the app as an ongoing charity for you and us';

  @override
  String get shareVerb => 'Share';

  @override
  String get athanPerPrayer => 'Adhan for each prayer';

  @override
  String get fajrPrayer => 'Fajr prayer';

  @override
  String get dhuhrPrayer => 'Dhuhr prayer';

  @override
  String get asrPrayer => 'Asr prayer';

  @override
  String get maghribPrayer => 'Maghrib prayer';

  @override
  String get ishaPrayer => 'Isha prayer';
}
