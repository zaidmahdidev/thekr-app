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

  @override
  String get collectionKindMultiple => 'Many verses';

  @override
  String get collectionKindMultipleHint =>
      'A set of verses you gather to reflect on, memorise or sort; they all stay saved.';

  @override
  String get collectionKindSingle => 'Single place';

  @override
  String get collectionKindSingleHint =>
      'One place that moves with you, like \"I reached here\": adding a verse moves the mark to it.';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorGrey => 'Grey';

  @override
  String get colorRed => 'Red';

  @override
  String get colorGreen => 'Green';

  @override
  String get khatmaSplitPages => 'By pages';

  @override
  String get khatmaSplitPagesHint => 'The same number of pages each day';

  @override
  String get khatmaSplitQuarters => 'By quarters';

  @override
  String get khatmaSplitQuartersHint =>
      'Each portion ends at the end of a hizb quarter';

  @override
  String get khatmaCatchUpRedistribute => 'Redistribute';

  @override
  String get khatmaCatchUpRedistributeHint =>
      'The rest is spread over the days left; the end date holds';

  @override
  String get khatmaCatchUpExtend => 'Extend';

  @override
  String get khatmaCatchUpExtendHint =>
      'The daily portion stays the same; the end date moves';

  @override
  String get mistakeHaraka => 'Vowel';

  @override
  String get mistakeLetter => 'Letter';

  @override
  String get mistakeWord => 'Word';

  @override
  String get mistakeTajweed => 'Tajweed';

  @override
  String get mistakeForgot => 'Forgotten';

  @override
  String get mistakeStop => 'Stopping and starting';

  @override
  String get readingThemeCream => 'Cream';

  @override
  String get readingThemeGreen => 'Green';

  @override
  String get readingThemeSepia => 'Paper';

  @override
  String get readingThemeDark => 'Night';

  @override
  String get readingThemeMidnight => 'Navy';

  @override
  String get tasmeeModeTasmee => 'Recite';

  @override
  String get tasmeeModeTasmeeHint =>
      'Words are hidden and appear as you recite';

  @override
  String get tasmeeModeCorrector => 'Corrector';

  @override
  String get tasmeeModeCorrectorHint =>
      'Words are shown and mistakes are flagged';

  @override
  String get tasmeeModeTeacher => 'Teacher';

  @override
  String get tasmeeModeTeacherHint =>
      'The reciter reads the verse, then you repeat it';

  @override
  String get tasmeeMistakePronunciation => 'Pronunciation';

  @override
  String get tasmeeMistakeTashkeel => 'Vowels';

  @override
  String get tasmeeMistakeTajweed => 'Tajweed';

  @override
  String get wordInfoMeaning => 'Meaning';

  @override
  String get wordInfoTasreef => 'Morphology';

  @override
  String get wordInfoEerab => 'Grammar';

  @override
  String get wordInfoRecitations => 'Readings';

  @override
  String get surahSectionIntro => 'About it';

  @override
  String get surahSectionNames => 'Its names';

  @override
  String get surahSectionPurposes => 'Its aims';

  @override
  String get surahSectionTopics => 'Its topics';

  @override
  String get surahSectionRevelation => 'Reasons of revelation';

  @override
  String get surahSectionGrace => 'Its virtue';

  @override
  String get surahSectionProphet => 'The Prophet\'s ﷺ guidance in it';

  @override
  String get reciterMurattal => 'Murattal';

  @override
  String get reciterMujawwad => 'Mujawwad';

  @override
  String get reciterMuallim => 'Teaching (Muallim)';

  @override
  String get tajweedLazimShort => 'Madd 6';

  @override
  String get tajweedLazimTitle => 'Necessary madd: six counts';

  @override
  String get tajweedLazimHint => 'A madd letter followed by a necessary sukun.';

  @override
  String get tajweedMuttasilShort => 'Madd 4–5';

  @override
  String get tajweedMuttasilTitle =>
      'Connected or separated madd: four or five counts';

  @override
  String get tajweedMuttasilHint =>
      'A madd letter followed by a hamza, in the same word (connected) or at the start of the next (separated).';

  @override
  String get tajweedJaizShort => 'Madd 2–4–6';

  @override
  String get tajweedJaizTitle => 'Permissible madd: two, four or six counts';

  @override
  String get tajweedJaizHint =>
      'Like the madd before a sukun when stopping at the end of a word.';

  @override
  String get tajweedTwoShort => 'Madd 2';

  @override
  String get tajweedTwoTitle => 'Madd of two counts';

  @override
  String get tajweedTwoHint => 'The letter is lengthened for two counts.';

  @override
  String get tajweedGhunnaShort => 'Ghunna';

  @override
  String get tajweedGhunnaTitle => 'Ikhfa and places of ghunna';

  @override
  String get tajweedGhunnaHint =>
      'A nasal sound of two counts, as in a doubled noon or meem and ikhfa.';

  @override
  String get tajweedQalqalaShort => 'Qalqala';

  @override
  String get tajweedQalqalaTitle => 'Qalqala';

  @override
  String get tajweedQalqalaHint =>
      'A bounce in the voice on one of the letters ق ط ب ج د with a sukun.';

  @override
  String get tajweedTafkhimShort => 'Tafkhim';

  @override
  String get tajweedTafkhimTitle => 'Tafkhim (heavy)';

  @override
  String get tajweedTafkhimHint =>
      'A letter pronounced with a full, heavy sound.';

  @override
  String get tajweedSilentShort => 'Silent';

  @override
  String get tajweedSilentTitle => 'Idgham, and silent letters';

  @override
  String get tajweedSilentHint =>
      'A letter written but not pronounced, like hamzat al-wasl and the sun lam, or merged into the next.';

  @override
  String get tasmeeErrMic =>
      'Allow the app to use the microphone in the phone settings, then try again';

  @override
  String get tasmeeErrNoSound =>
      'No sound came from the microphone; make sure the app is allowed to use it';

  @override
  String get tasmeeErrDownload =>
      'Could not download the recitation model; check your connection and try again';

  @override
  String get tasmeeErrInit =>
      'Could not prepare the recitation engine, try again';

  @override
  String get tasmeeErrEval => 'Could not check the recitation, try again';

  @override
  String get tasmeeErrRecord =>
      'Could not start recording; check the microphone permission and try again';

  @override
  String get tasmeeErrPage =>
      'Could not prepare this page for recitation, try again in a moment';

  @override
  String get tasmeeErrNoServer =>
      'Enter the recitation server address in the settings before starting';

  @override
  String get tasmeeErrServer =>
      'Could not reach the recitation server; check the address and connection';

  @override
  String get tasmeeErrGeneric => 'Could not finish the recitation, try again';

  @override
  String get tasmeeErrUnclear =>
      'We could not make out the recitation; read more clearly and hold the phone closer';

  @override
  String get notifKhatmaBody => 'Time for today\'s portion of the Quran';

  @override
  String get qCouldNotPlayTheRecitation =>
      'Could not play the recitation; check your internet connection';

  @override
  String get qLastRead => 'Last read';

  @override
  String get qKhatma => 'Khatma';

  @override
  String get qHorizontal => 'Horizontal';

  @override
  String get qGoToVerse => 'Go to verse';

  @override
  String get qListen => 'Listen';

  @override
  String get qPlay => 'Play';

  @override
  String get qRepeatEachVerse => 'Repeat each verse';

  @override
  String get qOnce => 'Once';

  @override
  String get qRepeatThePassage => 'Repeat the passage';

  @override
  String get qNonStop => 'Non-stop';

  @override
  String get qRepeatThePassageNonStop => 'Repeat the passage non-stop';

  @override
  String get qSpeed => 'Speed';

  @override
  String get qChange => 'Change';

  @override
  String get qSearchASurahByName => 'Search a surah by name or number';

  @override
  String get qDownloadRecitations => 'Download recitations';

  @override
  String get qToListenOffline => 'To listen offline';

  @override
  String get qDownload => 'Download';

  @override
  String get qFromSurah => 'From surah';

  @override
  String get qToSurah => 'To surah';

  @override
  String get qReciter => 'Reciter';

  @override
  String get qTheDownloadStoppedCheckYour =>
      'The download stopped. Check your connection and try again; what was downloaded is kept.';

  @override
  String get qNoDownloadedRecitationsYet => 'No downloaded recitations yet';

  @override
  String get qDeleteAllDownloadedRecitations =>
      'Delete all downloaded recitations?';

  @override
  String get qYouWillNeedTheInternet =>
      'You will need the internet to listen to them again.';

  @override
  String get qDeleteAll => 'Delete all';

  @override
  String get qDeleteThisReciterSRecitations =>
      'Delete this reciter\'s recitations';

  @override
  String get qChooseVerse => 'Choose verse';

  @override
  String get qPreviousVerse => 'Previous verse';

  @override
  String get qPause => 'Pause';

  @override
  String get qNextVerse => 'Next verse';

  @override
  String get qEnd => 'End';

  @override
  String get qRecitationFinished => 'Recitation finished';

  @override
  String get qOneVerse => 'One verse';

  @override
  String get qGoToVerse2 => 'Go to verse';

  @override
  String get qFavourites => 'Favourites';

  @override
  String get qAllReciters => 'All reciters';

  @override
  String get qStopSample => 'Stop sample';

  @override
  String get qListenToASample => 'Listen to a sample';

  @override
  String get qRemoveFromFavourites => 'Remove from favourites';

  @override
  String get qAddToFavourites => 'Add to favourites';

  @override
  String get qChooseTheSurah => 'Choose the surah';

  @override
  String get qPassage => 'Passage';

  @override
  String get qBack5Seconds => 'Back 5 seconds';

  @override
  String get qForward5Seconds => 'Forward 5 seconds';

  @override
  String get qVersesCopied => 'Verses copied';

  @override
  String get qVerseCopied => 'Verse copied';

  @override
  String get qNote => 'Note';

  @override
  String get qTafsir => 'Tafsir';

  @override
  String get qVerses => 'Verses';

  @override
  String get qVerse => 'Verse';

  @override
  String get qContinue => 'Continue';

  @override
  String get qFromTo => 'From… to';

  @override
  String get qTapAnyWordInThe =>
      'Tap any word in the verse to see its meaning and hear it';

  @override
  String get qPreviousWord => 'Previous word';

  @override
  String get qNextWord => 'Next word';

  @override
  String get qEditTheMistakeMark => 'Edit the mistake mark';

  @override
  String get qMarkAMistakeInThis => 'Mark a mistake in this word';

  @override
  String get qListen2 => 'Listen';

  @override
  String get qCouldNotShowThisInformation => 'Could not show this information';

  @override
  String get commonResume => 'Resume';

  @override
  String get qStopScrolling => 'Stop scrolling';

  @override
  String get qRecite => 'Recite';

  @override
  String get qMushafView => 'Mushaf view';

  @override
  String get qVersesWithTafsir => 'Verses with tafsir';

  @override
  String get qAutoScroll => 'Auto-scroll';

  @override
  String get qReadingSettings => 'Reading settings';

  @override
  String get qRecitationMode => 'Recitation mode';

  @override
  String get qBack => 'Back';

  @override
  String get qIndex => 'Index';

  @override
  String get qSearch => 'Search';

  @override
  String get qBookmarks => 'Bookmarks';

  @override
  String get qYourCollectionsAndNotes => 'Your collections and notes';

  @override
  String get qNewCollection => 'New collection';

  @override
  String get qKhatmas => 'Khatmas';

  @override
  String get qStartAKhatma => 'Start a khatma';

  @override
  String get qNotes => 'Notes';

  @override
  String get qNoNotes => 'No notes';

  @override
  String get qMistakes => 'Mistakes';

  @override
  String get qNoMistakes => 'No mistakes';

  @override
  String get qCollectYourVerses => 'Collect your verses';

  @override
  String get qCreateACollection => 'Create a collection';

  @override
  String get qToday => 'Today';

  @override
  String get qYesterday => 'Yesterday';

  @override
  String get qNoVerses => 'No verses';

  @override
  String get qTwoVerses => 'Two verses';

  @override
  String get qManyVerses => 'Many verses';

  @override
  String get qOnePlace => 'One place';

  @override
  String get qAVerseWasRemoved => 'A verse was removed';

  @override
  String get qTheCollectionIsEmptyAnd =>
      'The collection is empty and will be deleted.';

  @override
  String get qSingleOnePlace => 'Single · one place';

  @override
  String get qEditCollection => 'Edit collection';

  @override
  String get qDeleteCollection => 'Delete collection';

  @override
  String get qClearAll => 'Clear all';

  @override
  String get qSelectAll => 'Select all';

  @override
  String get qDate => 'Date';

  @override
  String get qMushafOrder => 'Mushaf order';

  @override
  String get qSelect => 'Select';

  @override
  String get qASingleMarkItMoves =>
      'A single mark: it moves to any verse you add to it, so it is always where you reached.';

  @override
  String get qYouHaveNotPlacedThe => 'You have not placed the mark yet';

  @override
  String get qYouAreNowAt => 'You are now at';

  @override
  String get qYourPlaces => 'Your places';

  @override
  String get qReflection => 'Reflection';

  @override
  String get collectionPresetMemorise => 'Memorising';

  @override
  String get qReview => 'Review';

  @override
  String get qDuas => 'Duas';

  @override
  String get qIReachedHere => 'I reached here';

  @override
  String get qTodaySPortion => 'Today\'s portion';

  @override
  String get qKhatma2 => 'Khatma';

  @override
  String get qWriteANameForThe => 'Write a name for the collection';

  @override
  String get qYouAlreadyHaveACollection =>
      'You already have a collection with this name';

  @override
  String get qCollectionName => 'Collection name';

  @override
  String get qType => 'Type';

  @override
  String get qColour => 'Colour';

  @override
  String get qEGReflectionMemorising => 'e.g. Reflection, Memorising...';

  @override
  String get qOk => 'OK';

  @override
  String get qNoNotesYet => 'No notes yet';

  @override
  String get qLongPressAVerseThen =>
      'Long-press a verse, then «Note» to write a reflection or a benefit to come back to.';

  @override
  String get qNoteDeleted => 'Note deleted';

  @override
  String get qEditNote => 'Edit note';

  @override
  String get qDiscardChanges => 'Discard changes?';

  @override
  String get qTheNoteIsNotSaved => 'The note is not saved yet.';

  @override
  String get qDiscard => 'Discard';

  @override
  String get qDeleteTheNote => 'Delete the note?';

  @override
  String get qDeleteNote => 'Delete note';

  @override
  String get qSave => 'Save';

  @override
  String get qWriteYourReflectionOrA =>
      'Write your reflection or a benefit about this verse...';

  @override
  String get qUndo => 'Undo';

  @override
  String get qHide => 'Hide';

  @override
  String get qVerseNumberOrAWord => 'Verse number or a word from it';

  @override
  String get qCouldNotLoadTheVerses => 'Could not load the verses';

  @override
  String get qNoVerseWithThisNumber => 'No verse with this number or text';

  @override
  String get qSurahs => 'Surahs';

  @override
  String get qJuz => 'Juz';

  @override
  String get qHideQuarters => 'Hide quarters';

  @override
  String get qShowQuarters => 'Show quarters';

  @override
  String get qChooseAVerse => 'Choose a verse';

  @override
  String get qCloseTheVerseList => 'Close the verse list';

  @override
  String get qClear => 'Clear';

  @override
  String get qLoadingTheIndex => 'Loading the index…';

  @override
  String get qNoSurahWithThisName => 'No surah with this name';

  @override
  String get qTryPartOfTheName =>
      'Try part of the name, like «Baqara», or the surah number, like 18';

  @override
  String get qMeccan => 'Meccan';

  @override
  String get qMedinan => 'Medinan';

  @override
  String get qTodaySPortionDone => 'Today\'s portion done';

  @override
  String get qContinueReading => 'Continue reading';

  @override
  String get qStartReading => 'Start reading';

  @override
  String get qKhatmaName => 'Khatma name';

  @override
  String get qRename => 'Rename';

  @override
  String get qProgress => 'Progress';

  @override
  String get qDaysInARow => 'Days in a row';

  @override
  String get qDays => 'Days';

  @override
  String get qIfYouMissADay => 'If you miss a day';

  @override
  String get qContinuousKhatma => 'Continuous khatma';

  @override
  String get qWhenItIsDoneA =>
      'When it is done, a new khatma with the same settings starts by itself';

  @override
  String get qNoReminder => 'No reminder';

  @override
  String get qYourProgressInThisKhatma =>
      'Your progress in this khatma will be deleted.';

  @override
  String get qDeleteKhatma => 'Delete khatma';

  @override
  String get qComplete => 'Complete';

  @override
  String get qPartial => 'Partial';

  @override
  String get qMissed => 'Missed';

  @override
  String get khatmaDayToday => 'Today';

  @override
  String get qDuaForCompletingTheQuran => 'Dua for completing the Quran';

  @override
  String get qDuaForCompletingTheQuran2 => 'Dua for completing the Quran';

  @override
  String get qStartANewKhatma => 'Start a new khatma';

  @override
  String get qLessThanHalfAJuz => 'Less than half a juz a day';

  @override
  String get qAboutHalfAJuzA => 'About half a juz a day';

  @override
  String get qAboutOneJuzADay => 'About one juz a day';

  @override
  String get qAboutOneAndAHalf => 'About one and a half juz a day';

  @override
  String get qCompleteTheQuranWithA =>
      'Complete the Quran with a plan that suits you';

  @override
  String get qNewKhatma => 'New khatma';

  @override
  String get qKhatmasYouCompleted => 'Khatmas you completed';

  @override
  String get qStartTheKhatma => 'Start the khatma';

  @override
  String get qKhatmaNameEGRamadan => 'Khatma name (e.g. Ramadan khatma)';

  @override
  String get qDuration => 'Duration';

  @override
  String get qOtherDuration => 'Other duration';

  @override
  String get qNumberOfDays => 'Number of days';

  @override
  String get qStart => 'Start';

  @override
  String get qFromAlFatiha => 'From Al-Fatiha';

  @override
  String get qPortionSplit => 'Portion split';

  @override
  String get qTafsirUnderTheVerses => 'Tafsir under the verses';

  @override
  String get qNoTafsir => 'No tafsir';

  @override
  String get qOtherTafsirsFromTheLibrary => 'Other tafsirs from the library';

  @override
  String get qNote2 => 'Note';

  @override
  String get qListenFromThisVerse => 'Listen from this verse';

  @override
  String get qVerseOptions => 'Verse options';

  @override
  String get qShowLess => 'Show less';

  @override
  String get qMore => 'More';

  @override
  String get qNoMarkedMistakes => 'No marked mistakes';

  @override
  String get qLongPressAVerseThen2 =>
      'Long-press a verse, then the pencil beside a word to mark a mistake in it.';

  @override
  String get qShowThemOnThePages => 'Show them on the pages';

  @override
  String get qTheVerseSMarksWere => 'The verse\'s marks were cleared';

  @override
  String get qMistakeMark => 'Mistake mark';

  @override
  String get qEditTheMark => 'Edit the mark';

  @override
  String get qPlaceTheMark => 'Place the mark';

  @override
  String get qClearIt => 'Clear it';

  @override
  String get qMistakeType => 'Mistake type';

  @override
  String get qTimes => 'Times';

  @override
  String get qNoteOptional => 'Note (optional)';

  @override
  String get qTheLastReadMarkWas => 'The last-read mark was removed';

  @override
  String get qTheLastReadMarkWas2 =>
      'The last-read mark was placed on this page';

  @override
  String get qRemoveTheLastReadMark => 'Remove the last-read mark';

  @override
  String get qPlaceTheLastReadMark => 'Place the last-read mark';

  @override
  String get qSurahInformation => 'Surah information';

  @override
  String get qFromVerse => 'From verse';

  @override
  String get qToVerse => 'To verse';

  @override
  String get qPage => 'Page';

  @override
  String get qSurah => 'Surah';

  @override
  String get qFrom => 'From';

  @override
  String get qTo => 'To';

  @override
  String get qRecentSearches => 'Recent searches';

  @override
  String get qSearchForAVerseOr => 'Search for a verse or surah';

  @override
  String get qSearchTheHolyQuran => 'Search the Holy Quran';

  @override
  String get qKeepTyping => 'Keep typing';

  @override
  String get qTypeAtLeastTwoLetters =>
      'Type at least two letters to search the verses.';

  @override
  String get qCheckTheWordOrTry => 'Check the word, or try part of it.';

  @override
  String get qTurnOffExactMatch => 'Turn off exact match';

  @override
  String get qOccurrences => 'Occurrences';

  @override
  String get qExactMatch => 'Exact match';

  @override
  String get qAppearance => 'Appearance';

  @override
  String get qReading => 'Reading';

  @override
  String get qTajweedColours => 'Tajweed colours';

  @override
  String get qColourTheLettersByThe =>
      'Colour the letters by the tajweed rules';

  @override
  String get qTajweedColoursGuide => 'Tajweed colours guide';

  @override
  String get qLearnWhatEachColourMeans => 'Learn what each colour means';

  @override
  String get qPageTurning => 'Page turning';

  @override
  String get qKeepTheScreenOn => 'Keep the screen on';

  @override
  String get qTheScreenStaysOnWhile => 'The screen stays on while reading';

  @override
  String get qRecitations => 'Recitations';

  @override
  String get qRestoreTheDefaultSettings => 'Restore the default settings?';

  @override
  String get qRestore => 'Restore';

  @override
  String get qRestoreDefaultSettings => 'Restore default settings';

  @override
  String get qChooseAColourToSee =>
      'Choose a colour to see its example from the Mushaf';

  @override
  String get qTheColoursHelpWithReading =>
      'The colours help with reading; mastering the rules comes from learning with a teacher.';

  @override
  String get shareContinued => 'Continued';

  @override
  String get qCouldNotCreateTheImage => 'Could not create the image';

  @override
  String get qNone => 'None';

  @override
  String get qInTheOrderYouChoose => 'In the order you choose';

  @override
  String get qDownloadATafsirFromThe =>
      'Download a tafsir from the tafsir library to show it here';

  @override
  String get qOptions => 'Options';

  @override
  String get qAppSignature => 'App signature';

  @override
  String get qImage => 'Image';

  @override
  String get qText => 'Text';

  @override
  String get qRevelation => 'Revelation';

  @override
  String get qVerses2 => 'Verses';

  @override
  String get qOrder => 'Order';

  @override
  String get qJuz2 => 'Juz';

  @override
  String get qRead => 'Read';

  @override
  String get qAboutTheSurah => 'About the surah';

  @override
  String get qTafsirLibrary => 'Tafsir library';

  @override
  String get qTafsirCopied => 'Tafsir copied';

  @override
  String get qCouldNotReadThisTafsir => 'Could not read this tafsir';

  @override
  String get qNoUnusualWordsThatNeed =>
      'No unusual words that need explaining in this verse';

  @override
  String get qAlWahidiMentionsNoReason =>
      'Al-Wahidi mentions no reason of revelation for this verse';

  @override
  String get qThisBookHasNoTafsir => 'This book has no tafsir for this verse';

  @override
  String get qHideTheChains => 'Hide the chains';

  @override
  String get qShowTheChains => 'Show the chains';

  @override
  String get qAlWahidiSNarrationsWith =>
      'Al-Wahidi\'s narrations with their chains; some are sound and some are not.';

  @override
  String get qQuranText => 'Quran text';

  @override
  String get qTafsirText => 'Tafsir text';

  @override
  String get qShownBooksAppearUnderEach =>
      'Shown books appear under each verse in this order; drag the handle to change it';

  @override
  String get qHidden => 'Hidden';

  @override
  String get qAllTafsirsAreDownloadedOn =>
      'All tafsirs are downloaded on your phone';

  @override
  String get qDownloadFailedCheckYourConnection =>
      'Download failed; check your connection';

  @override
  String get qShow => 'Show';

  @override
  String get qListenToTheVerse => 'Listen to the verse';

  @override
  String get qBackToTheMushaf => 'Back to the Mushaf';

  @override
  String get qAccuracy => 'Accuracy';

  @override
  String get qHideWords => 'Hide words';

  @override
  String get qShowWords => 'Show words';

  @override
  String get qStartOver => 'Start over';

  @override
  String get qRecitationSettings => 'Recitation settings';

  @override
  String get qDownloadTheRecitationModelTo =>
      'Download the recitation model to start';

  @override
  String get qPreparingTheMicrophone => 'Preparing the microphone…';

  @override
  String get qChecking => 'Checking…';

  @override
  String get qYouFinishedThePageMay =>
      'You finished the page, may Allah bless you';

  @override
  String get qTapSoTheReciterReads =>
      'Tap so the reciter reads, then repeat after him';

  @override
  String get qTapToStartThenRecite => 'Tap to start, then recite from memory';

  @override
  String get qPreparingTheEngine => 'Preparing the engine…';

  @override
  String get qRecordingTapToStopWhen =>
      'Recording; tap to stop when you finish';

  @override
  String get qStartRecitingFromAnyVerse =>
      'Start reciting from any verse on the page';

  @override
  String get qListening => 'Listening…';

  @override
  String get qCorrectTheWordThenContinue => 'Correct the word, then continue';

  @override
  String get qPaused => 'Paused';

  @override
  String get qTheRecitationWasNotRecognised =>
      'The recitation was not recognised · tap for details';

  @override
  String get qRecitationComplete => 'Recitation complete';

  @override
  String get qSomethingIsMissingInThe => 'Something is missing in the word';

  @override
  String get qSomethingExtraInTheWord => 'Something extra in the word';

  @override
  String get qListening2 => 'Listening…';

  @override
  String get qRepeatTheWord => 'Repeat the word';

  @override
  String get qAccept => 'Accept';

  @override
  String get qSkip => 'Skip';

  @override
  String get qTapRepeatTheWordThen =>
      'Tap «Repeat the word», then say it correctly';

  @override
  String get qSayTheWordNow => 'Say the word now…';

  @override
  String get qWellDoneSaidCorrectly => 'Well done, said correctly';

  @override
  String get qStillNotRightTryAgain => 'Still not right, try again';

  @override
  String get qDownloadingTheModel => 'Downloading the model…';

  @override
  String get qYouCanCloseThisThe =>
      'You can close this; the download continues';

  @override
  String get qTheModelIsReady => 'The model is ready';

  @override
  String get qDeleteTheRecitationModel => 'Delete the recitation model?';

  @override
  String get qDownloadTheModel => 'Download the model';

  @override
  String get qRecitationMode2 => 'Recitation mode';

  @override
  String get qTheRecitationStartsOverWhen =>
      'The recitation starts over when you change it';

  @override
  String get qStartReciting => 'Start reciting';

  @override
  String get qPleaseWait => 'Please wait';

  @override
  String get qDownloadTheRecitationModel => 'Download the recitation model';

  @override
  String get qDownloading => 'Downloading';

  @override
  String get qRecitationResult => 'Recitation result';

  @override
  String get tasmeeAgain => 'Again';

  @override
  String get qNextPage => 'Next page';

  @override
  String get qMistakes2 => 'Mistakes';

  @override
  String get qAutomaticCorrectionCanBeWrong =>
      'Automatic correction can be wrong and does not replace a certified teacher.';

  @override
  String get qMashaAllahPerfectlyMemorised =>
      'Masha\'Allah, perfectly memorised';

  @override
  String get qWellDoneAFewMistakes => 'Well done, a few mistakes';

  @override
  String get qGoodReviewTheMarkedPlaces => 'Good; review the marked places';

  @override
  String get qThePageNeedsReview => 'The page needs review';

  @override
  String get qCorrectWords => 'Correct words';

  @override
  String get qWordsWithMistakes => 'Words with mistakes';

  @override
  String get qWellDoneNoMistakesIn =>
      'Well done! No mistakes in this recitation';

  @override
  String get qWeCouldNotCheckThe => 'We could not check the recitation';

  @override
  String get qInThisModeWordsDo =>
      'In this mode words do not appear while reciting; the result shows after you stop.';

  @override
  String get qServerAddress => 'Server address';

  @override
  String get qTestConnection => 'Test connection';

  @override
  String get qConnectedToTheServer => 'Connected to the server';

  @override
  String get qCouldNotConnectCheckThe => 'Could not connect; check the address';

  @override
  String get qMode => 'Mode';

  @override
  String get qShowAllThePageS =>
      'Show all the page\'s words to review before reciting';

  @override
  String get qWordsAreAlwaysShownIn => 'Words are always shown in this mode';

  @override
  String get qEngine => 'Engine';

  @override
  String get qOnThePhone => 'On the phone';

  @override
  String get qWorksOfflineAndMarksWords =>
      'Works offline and marks words as you recite';

  @override
  String get qServer => 'Server';

  @override
  String get qChecksTheRecitationAfterYou =>
      'Checks the recitation after you stop; needs a server address';

  @override
  String get qAutomaticCorrectionCanBeWrong2 =>
      'Automatic correction can be wrong and does not replace a certified teacher; it is less accurate with children under 12.';

  @override
  String get pageFlowVertical => 'Vertical';

  @override
  String surahTitle(Object name) {
    return 'Surah $name';
  }

  @override
  String surahAyah(Object surah, Object ayah) {
    return 'Surah $surah · verse $ayah';
  }

  @override
  String tafsirSpan(Object from, Object to) {
    return 'Tafsir of verses $from–$to together';
  }

  @override
  String wirdDoneFrom(Object name) {
    return 'You finished today\'s portion of «$name»';
  }

  @override
  String verseJuzPage(Object ayah, Object juz, Object page) {
    return 'Verse $ayah · $juz · page $page';
  }

  @override
  String timesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      two: 'Twice',
      one: 'Once',
    );
    return '$_temp0';
  }

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses',
      one: '1 verse',
      zero: 'No verses',
    );
    return '$_temp0';
  }

  @override
  String pagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String surahsDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count surahs downloaded',
      one: '1 surah downloaded',
    );
    return '$_temp0';
  }

  @override
  String downloadedTab(Object count) {
    return 'Downloaded ($count)';
  }

  @override
  String downloadVersesHint(Object count) {
    return '$count verses · saved on your phone, play offline';
  }

  @override
  String downloadingSurah(Object name) {
    return 'Downloading Surah $name';
  }

  @override
  String downloadContinues(Object reciter) {
    return '$reciter · the download continues while you read';
  }

  @override
  String allCount(Object count) {
    return 'All ($count)';
  }

  @override
  String deleteReciterDownloads(Object reciter) {
    return 'Delete all downloaded recitations of $reciter?';
  }

  @override
  String numberedSurah(Object number, Object name) {
    return '$number. Surah $name';
  }

  @override
  String deleteSurahQ(Object name) {
    return 'Delete Surah $name?';
  }

  @override
  String byReciter(Object reciter) {
    return 'Recited by $reciter.';
  }

  @override
  String downloadingPercent(Object percent) {
    return 'Downloading · $percent%';
  }

  @override
  String fromTo(Object from, Object to) {
    return 'From $from to $to';
  }

  @override
  String rangeTitle(Object surah, Object from, Object to) {
    return '$surah · verses $from to $to';
  }

  @override
  String surahVerse(Object surah, Object ayah) {
    return '$surah · verse $ayah';
  }

  @override
  String wordNumber(Object n) {
    return 'Word $n';
  }

  @override
  String wordOf(Object n, Object total) {
    return 'Word $n of $total';
  }

  @override
  String wordInfoNeedsDownload(Object kind) {
    return '$kind needs a one-time download, then works offline.';
  }

  @override
  String wordInfoNone(Object kind) {
    return 'No $kind information for this word';
  }

  @override
  String surahPageJuz(Object surah, Object page, Object juz) {
    return '$surah · page $page · juz $juz';
  }

  @override
  String surahJuz(Object surah, Object juz) {
    return 'Surah $surah · Juz $juz';
  }

  @override
  String pageJuz(Object page, Object juz) {
    return 'Page $page · Juz $juz';
  }

  @override
  String pageNumber(Object page) {
    return 'Page $page';
  }

  @override
  String pageShort(Object page) {
    return 'p. $page';
  }

  @override
  String get collectionsEmptyHint =>
      'Gather verses to reflect on or memorise, or place an «I reached here» mark that moves with you. Each collection colours its verses on the page.';

  @override
  String removedVerses(Object count) {
    return '$count removed';
  }

  @override
  String fromCollection(Object what, Object name) {
    return '$what from «$name»';
  }

  @override
  String deleteNamedQ(Object name) {
    return 'Delete «$name»?';
  }

  @override
  String collectionDeleteMessage(Object count) {
    return 'The collection holds $count; they will be deleted with it and their colours removed from the pages.';
  }

  @override
  String collectionDeleted(Object name) {
    return 'Collection «$name» deleted';
  }

  @override
  String multipleWithCount(Object count) {
    return 'Many · $count';
  }

  @override
  String deleteCount(Object count) {
    return 'Delete ($count)';
  }

  @override
  String noVersesIn(Object name) {
    return 'No verses in «$name» yet';
  }

  @override
  String longPressThenChoose(Object name) {
    return 'Long-press a verse on the page, then choose «$name».';
  }

  @override
  String get lastReadHint =>
      'Long-press the verse you reached and choose «Last read» to come back to it from here.';

  @override
  String kindLocked(Object description) {
    return '$description\nThe type can\'t be changed because the collection holds more than one verse.';
  }

  @override
  String surahMeta(Object count, Object page) {
    return '$count verses  ·  page $page';
  }

  @override
  String khatmaRound(Object name, Object round) {
    return '$name · round $round';
  }

  @override
  String khatmaProgress(Object read, Object total, Object end) {
    return '$read of $total · ends $end';
  }

  @override
  String todayPages(Object read, Object total) {
    return '$read/$total p.';
  }

  @override
  String readUntilPage(Object page) {
    return 'I read up to p. $page';
  }

  @override
  String khatmaFinishedOn(Object date) {
    return 'Completed, praise be to Allah, on $date';
  }

  @override
  String khatmaStartedEnds(Object start, Object end) {
    return 'Started $start · ends $end';
  }

  @override
  String ofPages(Object total) {
    return 'of $total pages';
  }

  @override
  String reminderAt(Object time) {
    return 'At $time · tap to change';
  }

  @override
  String khatmaDoneTitle(Object name) {
    return 'You completed «$name»';
  }

  @override
  String khatmaAcceptedIn(Object days) {
    return 'May Allah accept from you, in $days';
  }

  @override
  String khatmaNextStarted(Object round) {
    return '«Round $round» started by itself with the same settings; today\'s portion is ready in «Khatmas».';
  }

  @override
  String pagesRange(Object from, Object to) {
    return 'Pages $from–$to';
  }

  @override
  String aboutJuzDaily(Object count) {
    return 'About $count juz a day';
  }

  @override
  String get khatmaPanelHint =>
      'Choose the duration; the Mushaf is split into a daily portion for you, and what you read is counted by itself.';

  @override
  String finishedOn(Object date) {
    return 'Completed $date';
  }

  @override
  String khatmaPlanSummary(Object pages, Object juz, Object date) {
    return '$pages a day ($juz); you will finish, in sha Allah, on $date';
  }

  @override
  String fromPage(Object page) {
    return 'From page $page';
  }

  @override
  String surahAyahPage(Object surah, Object ayah, Object page) {
    return 'Surah $surah · verse $ayah · p. $page';
  }

  @override
  String wordSurahAyah(Object word, Object surah, Object ayah) {
    return 'Word $word · Surah $surah · verse $ayah';
  }

  @override
  String ayahNumber(Object n) {
    return 'Verse $n';
  }

  @override
  String goToVerse(Object title, Object ayah) {
    return 'Go to $title · verse $ayah';
  }

  @override
  String get searchIntro =>
      'Type a word from a verse or a surah name; no need for diacritics.\nTo jump straight to a verse, type «2:255» or «Al-Baqara 255».';

  @override
  String noResultsFor(Object query) {
    return 'No results for «$query»';
  }

  @override
  String get wholeWordHint =>
      'Exact match looks for the whole word. Turn it off to find the word inside other words.';

  @override
  String get restoreReadingMessage =>
      'Colours, tajweed, font size and page turning go back to how they were at first. Your bookmarks, notes and khatmas stay as they are.';

  @override
  String tafsirContinues(Object ref) {
    return 'Tafsir continues · $ref';
  }

  @override
  String verseN(Object n) {
    return 'Verse $n';
  }

  @override
  String shareMaxVerses(Object max) {
    return 'At most $max verses per share';
  }

  @override
  String shareNImages(Object n) {
    return 'Share $n images';
  }

  @override
  String descentOrder(Object n) {
    return 'Revelation order $n';
  }

  @override
  String surahWords(Object n) {
    return '$n words';
  }

  @override
  String sourceLabel(Object source) {
    return 'Source: $source';
  }

  @override
  String myBooks(Object n) {
    return 'My books ($n)';
  }

  @override
  String downloadTab(Object n) {
    return 'Download ($n)';
  }

  @override
  String tafsirAdded(Object name) {
    return '$name downloaded and added';
  }

  @override
  String tasmeeWords(Object done, Object total) {
    return 'Words $done / $total';
  }

  @override
  String tasmeeDownloadingModel(Object percent) {
    return 'Downloading the model $percent';
  }

  @override
  String tasmeeModelOnce(Object size) {
    return 'One time · about $size MB · works offline';
  }

  @override
  String tasmeeVerseOf(Object verse, Object total) {
    return 'Verse $verse / $total';
  }

  @override
  String teacherListenAgain(Object verse) {
    return 'Listen again; the reciter reads verse $verse';
  }

  @override
  String teacherReading(Object verse, Object total) {
    return 'The reciter reads verse $verse of $total';
  }

  @override
  String yourTurnStop(Object verse) {
    return 'Your turn: recite verse $verse, then tap to stop';
  }

  @override
  String yourTurn(Object verse) {
    return 'Your turn: recite verse $verse';
  }

  @override
  String pageDoneAccuracy(Object acc) {
    return 'Page done · accuracy $acc';
  }

  @override
  String continueFromVerse(Object verse) {
    return 'Tap to continue from verse $verse';
  }

  @override
  String recitationDoneAccuracy(Object acc) {
    return 'Recitation complete · accuracy $acc';
  }

  @override
  String mistakeIn(Object kind) {
    return '$kind mistake';
  }

  @override
  String expectedText(Object text) {
    return 'Expected: $text';
  }

  @override
  String spokenText(Object text) {
    return 'Heard: $text';
  }

  @override
  String stillMistakeIn(Object kind) {
    return 'Still a $kind mistake';
  }

  @override
  String modelOffline(Object size) {
    return 'Recitation works offline · about $size MB';
  }

  @override
  String modelFrees(Object size) {
    return 'About $size MB will be freed; you will need to download it again before the next recitation.';
  }

  @override
  String modelDownloadOnce(Object size) {
    return 'The model is downloaded once (about $size MB), then recitation works offline.';
  }

  @override
  String juzName(Object n) {
    return 'Juz $n';
  }

  @override
  String hizbName(Object n) {
    return 'Hizb $n';
  }

  @override
  String hizbQuarter(Object n) {
    return '¼ Hizb $n';
  }

  @override
  String hizbHalf(Object n) {
    return '½ Hizb $n';
  }

  @override
  String hizbThreeQuarters(Object n) {
    return '¾ Hizb $n';
  }

  @override
  String get commaSeparator => ', ';

  @override
  String verseHeading(Object n) {
    return '— Verse $n:';
  }

  @override
  String get qTheBeautifulNamesOfAllah => 'The Beautiful Names of Allah';

  @override
  String get qGotIt => 'Got it';

  @override
  String get qShowAsAList => 'Show as a list';

  @override
  String get qShowAsPages => 'Show as pages';

  @override
  String get qAllAdhkarCompleted => 'All adhkar completed';

  @override
  String get qMayAllahAcceptFromYou => 'May Allah accept from you';

  @override
  String get qMyAdhkar => 'My adhkar';

  @override
  String get qNoAdhkarAddedYet => 'No adhkar added yet';

  @override
  String get qAddYourOwnAdhkarAnd =>
      'Add your own adhkar and share them with those you love';

  @override
  String get qAddANewDhikr => 'Add a new dhikr';

  @override
  String get qWriteTheDhikrHere => 'Write the dhikr here...';

  @override
  String get qPleaseEnterTheDhikrText => 'Please enter the dhikr text';

  @override
  String get qItsVirtueOptional => 'Its virtue (optional)';

  @override
  String get qSaveChanges => 'Save changes';

  @override
  String get qEdit => 'Edit';

  @override
  String get qDhikrCopied => 'Dhikr copied';

  @override
  String get qAreYouSureYouWant =>
      'Are you sure you want to delete this dhikr?';

  @override
  String get qEditDhikr => 'Edit dhikr';

  @override
  String get qEid => 'Eid';

  @override
  String get qOccasion => 'Occasion';

  @override
  String get qRecommendedFast => 'Recommended fast';

  @override
  String get qSunnah => 'Sunnah';

  @override
  String get qTheHijriDateMayDiffer =>
      'The Hijri date may differ by a day from the moon sighting in your country.';

  @override
  String get qFastingIsRecommendedOnThis =>
      'Fasting is recommended on this day.';

  @override
  String get qFriday => 'Friday';

  @override
  String get qItIsRecommendedToRead =>
      'It is recommended to read Surah Al-Kahf and send abundant salawat upon the Prophet ﷺ.';

  @override
  String get qNoSpecialOccasionsOnThis => 'No special occasions on this day.';

  @override
  String get qTomorrow => 'Tomorrow';

  @override
  String get qInTwoDays => 'In two days';

  @override
  String get weekdaySatShort => 'Sat';

  @override
  String get weekdaySunShort => 'Sun';

  @override
  String get weekdayMonShort => 'Mon';

  @override
  String get weekdayTueShort => 'Tue';

  @override
  String get weekdayWedShort => 'Wed';

  @override
  String get weekdayThuShort => 'Thu';

  @override
  String get weekdayFriShort => 'Fri';

  @override
  String get qUpcomingOccasions => 'Upcoming occasions';

  @override
  String get qRegularSunnahPrayers => 'Regular sunnah prayers';

  @override
  String get qNightPrayer => 'Night prayer';

  @override
  String get qQuranPortion => 'Quran portion';

  @override
  String get qBackToThisMonth => 'Back to this month';

  @override
  String get qVoluntaryActsAndAdhkar => 'Voluntary acts and adhkar';

  @override
  String get qMonthDetails => 'Month details';

  @override
  String get qCurrentStreak => 'Current streak';

  @override
  String get qLongestStreak => 'Longest streak';

  @override
  String get qFullDaysThisMonth => 'Full days this month';

  @override
  String get qYourDayYouPrayedThem =>
      'Your day: you prayed them all, may Allah accept';

  @override
  String get qYourDayTickWhatYou => 'Your day: tick what you did';

  @override
  String get qDuasAndAdhkar => 'Duas and adhkar';

  @override
  String get qNotes2 => 'Notes';

  @override
  String get qAboutHajj => 'About Hajj';

  @override
  String get qWhatIsHajj => 'What is Hajj?';

  @override
  String get qItsRulingAndConditions => 'Its ruling and conditions';

  @override
  String get qTimeOfHajj => 'Time of Hajj';

  @override
  String get qVirtueOfHajj => 'Virtue of Hajj';

  @override
  String get qPillarsAndObligationsOfHajj => 'Pillars and obligations of Hajj';

  @override
  String get qPermitAndRegistration => 'Permit and registration';

  @override
  String get qNoHajjWithoutAPermit => 'No Hajj without a permit';

  @override
  String get qOfficialSources => 'Official sources';

  @override
  String get qNusukPlatform => 'Nusuk platform';

  @override
  String get qMinistryOfHajjAndUmrah => 'Ministry of Hajj and Umrah';

  @override
  String get qHajjGuide => 'Hajj guide';

  @override
  String get qLearnHajjBeforeYouTravel => 'Learn Hajj before you travel';

  @override
  String get qASimpleReferenceForAll =>
      'A simple reference for all ages, explaining the rites day by day with their evidence.';

  @override
  String get qReadItAtHomeAt =>
      'Read it at home at ease; during Hajj, keep your phone in your pocket and devote yourself to worship.';

  @override
  String get qFirstStep => 'First step';

  @override
  String get qChooseYourTypeOfHajj => 'Choose your type of Hajj first';

  @override
  String get qTamattuQiranOrIfradIt =>
      'Tamattu, Qiran or Ifrad; it decides what you do after';

  @override
  String get qHajjAtAGlance => 'Hajj at a glance';

  @override
  String get qTheseAreTheStagesOf =>
      'These are the stages of Hajj in order. Tap any stage to read about it.';

  @override
  String get qLearnMore => 'Learn more';

  @override
  String get qItsRulingVirtuePillarsAnd =>
      'Its ruling, virtue, pillars and obligations';

  @override
  String get qWhatYouNeedBeforeBooking => 'What you need before booking';

  @override
  String get qWhereDoIEnterIhram => 'Where do I enter ihram?';

  @override
  String get qTheMiqatForWhereYou => 'The miqat for where you come from';

  @override
  String get qIhramProhibitions => 'Ihram prohibitions';

  @override
  String get qWhatIsForbiddenInIhram =>
      'What is forbidden in ihram and what is allowed';

  @override
  String get qSpecialRulingsAndFidya => 'Special rulings and fidya';

  @override
  String get qWomenTheSickTheSacrifice =>
      'Women, the sick, the sacrifice and fidya';

  @override
  String get qCommonMistakes => 'Common mistakes';

  @override
  String get qMistakesManyPeopleMakeAnd =>
      'Mistakes many people make, and what is right';

  @override
  String get qPackingList => 'Packing list';

  @override
  String get qWhatToTakeBeforeYou => 'What to take before you travel';

  @override
  String get qShareAPrintableSummary => 'Share a printable summary';

  @override
  String get qTypesOfHajj => 'Types of Hajj';

  @override
  String get qHowToPerformIt => 'How to perform it';

  @override
  String get qSacrificeHady => 'Sacrifice (hady)';

  @override
  String get qLeavingIhram => 'Leaving ihram';

  @override
  String get qBest => 'Best';

  @override
  String get qTarwiyah => 'Tarwiyah';

  @override
  String get qArafah => 'Arafah';

  @override
  String get qMuzdalifah => 'Muzdalifah';

  @override
  String get qDayOfSacrifice => 'Day of Sacrifice';

  @override
  String get qTashreeq => 'Tashreeq';

  @override
  String get qFarewell => 'Farewell';

  @override
  String get qHisnAlMuslim => 'Hisn al-Muslim';

  @override
  String get qMakkahLiveHolyQuran => 'Makkah live - Holy Quran';

  @override
  String get qLiveFromMasjidAlHaram => 'Live from Masjid al-Haram in Makkah';

  @override
  String get qMadinahLiveSunnahChannel => 'Madinah live - Sunnah channel';

  @override
  String get qLiveSunnahChannelFromThe =>
      'Live Sunnah channel from the Prophet\'s Mosque in Madinah';

  @override
  String get qNoInternetConnectionPleaseCheck =>
      'No internet connection; please check your network';

  @override
  String get qNoInternetConnection => 'No internet connection';

  @override
  String get qLiveStream => 'Live stream';

  @override
  String get qChooseAChannel => 'Choose a channel';

  @override
  String get qReloadTheStream => 'Reload the stream';

  @override
  String get qTryAgain => 'Try again';

  @override
  String get qLive => 'Live';

  @override
  String get qSearchForAProphet => 'Search for a prophet...';

  @override
  String get qNoResults => 'No results';

  @override
  String get qTheWholeStoryWasCopied => 'The whole story was copied';

  @override
  String get qTheStory => 'The story';

  @override
  String get qLessons => 'Lessons';

  @override
  String get qLessonsDrawnFromTheStory => 'Lessons drawn from the story above';

  @override
  String get qCopyTheStory => 'Copy the story';

  @override
  String get qPrevious => 'Previous';

  @override
  String get qNext => 'Next';

  @override
  String get qSource => 'Source';

  @override
  String get qBeingSourced => 'Being sourced';

  @override
  String get qAll => 'All';

  @override
  String get qFavourites2 => 'Favourites';

  @override
  String get qReciters => 'Reciters';

  @override
  String get qVariousRecitations => 'Various recitations';

  @override
  String get qAdhkarAndCalm => 'Adhkar and calm';

  @override
  String get qTafsirAndSciences => 'Tafsir and sciences';

  @override
  String get qTranslationsOfMeanings => 'Translations of meanings';

  @override
  String get qNoFavouriteStations => 'No favourite stations';

  @override
  String get qTapTheHeartBesideAny =>
      'Tap the heart beside any station to find it here.';

  @override
  String get qTryAnotherSearchWordOr =>
      'Try another search word or change the category.';

  @override
  String get qSearchForAReciterOr => 'Search for a reciter or station';

  @override
  String get qConnecting => 'Connecting…';

  @override
  String get qLoading => 'Loading…';

  @override
  String get qCouldNotPlay => 'Could not play';

  @override
  String get qTapPlayOrChooseFrom => 'Tap play or choose from the list';

  @override
  String get qPreviousStation => 'Previous station';

  @override
  String get qNextStation => 'Next station';

  @override
  String get qSleepTimerCancelled => 'Sleep timer cancelled';

  @override
  String get qReadyToPlay => 'Ready to play';

  @override
  String get qNoConnection => 'No connection';

  @override
  String get qChooseAStationToListen => 'Choose a station to listen';

  @override
  String get qNoInternetConnectionTheStream =>
      'No internet connection. The stream will come back by itself when you are online.';

  @override
  String get qCouldNotConnectToThis =>
      'Could not connect to this station. Try again or choose another.';

  @override
  String get qSleepTimer => 'Sleep timer';

  @override
  String get qRemoveFromFavourites2 => 'Remove from favourites';

  @override
  String get qAddToFavourites2 => 'Add to favourites';

  @override
  String get q1Hour => '1 hour';

  @override
  String get q2Hours => '2 hours';

  @override
  String get q15Hours => '1.5 hours';

  @override
  String get qTheStreamFadesOutAfter =>
      'The stream fades out after the time you choose.';

  @override
  String get qCancelTheTimer => 'Cancel the timer';

  @override
  String get qByLandOrSea => 'By land or sea';

  @override
  String get qByAir => 'By air';

  @override
  String get qLivingNearby => 'Living nearby';

  @override
  String get qForEveryone => 'For everyone';

  @override
  String get qForMenOnly => 'For men only';

  @override
  String get qForWomenOnly => 'For women only';

  @override
  String get qAboutUmrah => 'About Umrah';

  @override
  String get qWhatIsUmrah => 'What is Umrah?';

  @override
  String get qVirtueOfUmrah => 'Virtue of Umrah';

  @override
  String get qWhatUmrahIsMadeOf => 'What Umrah is made of';

  @override
  String get qWhenIsItDoneAnd => 'When is it done and how long does it take?';

  @override
  String get qEachDirectionHasAMiqat =>
      'Each direction has a miqat set by the Prophet ﷺ. How will you reach Makkah?';

  @override
  String get qTheFiveMiqats => 'The five miqats';

  @override
  String get qAnIllustrationOfDirectionsNot =>
      'An illustration of directions, not to scale. Tap a miqat for details.';

  @override
  String get qOrChooseWhereYouAre => 'Or choose where you are coming from';

  @override
  String get qWhereDoYouLive => 'Where do you live?';

  @override
  String get qTheBasisOfTheMiqats => 'The basis of the miqats';

  @override
  String get qWhatIsAllowedInIhram => 'What is allowed in ihram';

  @override
  String get qUmrahAtAGlance => 'Umrah at a glance';

  @override
  String get qTheseAreTheRitesOf =>
      'These are the rites of Umrah in order. Tap any rite to read about it.';

  @override
  String get qItsMeaningVirtueAndPillars => 'Its meaning, virtue and pillars';

  @override
  String get qHowToPerformIt2 => 'How to perform it';

  @override
  String get qYourMiqat => 'Your miqat';

  @override
  String get qNorth => 'North ↑';

  @override
  String get qMakkah => 'Makkah';

  @override
  String get qClearTheTicks => 'Clear the ticks';

  @override
  String get qUntickAllItems => 'Untick all items?';

  @override
  String get qAllReadyHaveAnEasy => 'All ready, have an easy journey';

  @override
  String get qYourPacking => 'Your packing';

  @override
  String get qLargerText => 'Larger text';

  @override
  String get qSmallerText => 'Smaller text';

  @override
  String get qLearnUmrahBeforeYouTravel => 'Learn Umrah before you travel';

  @override
  String get qASimpleInteractiveReferenceExplaining =>
      'A simple, interactive reference explaining the rites in order with their evidence.';

  @override
  String get qReadItAtHomeAt2 =>
      'Read it at home at ease; during Umrah, keep your phone in your pocket and devote yourself to worship.';

  @override
  String get qYouFinishedTheGuide => 'You finished the guide';

  @override
  String get qKnowingTheseMistakesBeforeYou =>
      'Knowing these mistakes before you travel helps you avoid them.';

  @override
  String get qMistake => 'Mistake';

  @override
  String get qCorrect => 'Correct';

  @override
  String get qIhram => 'Ihram';

  @override
  String get qEnteringTheHaram => 'Entering the Haram';

  @override
  String get qTawaf => 'Tawaf';

  @override
  String get qTwoRakAhsOfTawaf => 'Two rak\'ahs of tawaf';

  @override
  String get qSaI => 'Sa\'i';

  @override
  String get qShorteningTheHair => 'Shortening the hair';

  @override
  String get qPillar => 'Pillar';

  @override
  String gregorianTwoMonths(Object from, Object to, Object year) {
    return '$from - $to $year';
  }

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count days',
      one: 'In 1 day',
    );
    return '$_temp0';
  }

  @override
  String weekdayGregorianDate(
    Object weekday,
    Object day,
    Object month,
    Object year,
  ) {
    return '$weekday, $day $month $year';
  }

  @override
  String hajjStage(Object day, Object n, Object total) {
    return '$day · stage $n of $total';
  }

  @override
  String get externalSiteWarning =>
      'The button opens an outside website. Make sure it is the official site before entering any details or paying anything.';

  @override
  String talbiyahSay(Object talbiyah) {
    return 'When entering ihram, say: $talbiyah';
  }

  @override
  String get storyUnderReview =>
      'This story is under review and will be replaced by a sourced text from the books of scholars. Check anything quoted from these stories against trusted sources.';

  @override
  String sourceBookAuthor(Object book, Object author) {
    return 'Source: $book - $author';
  }

  @override
  String radioStopsIn(Object minutes) {
    return 'The stream will stop in $minutes minutes';
  }

  @override
  String minutesShort(Object minutes) {
    return '$minutes min';
  }

  @override
  String umrahStep(Object n, Object total) {
    return 'Rite $n of $total';
  }

  @override
  String evidenceLabel(Object evidence) {
    return 'Evidence: $evidence';
  }

  @override
  String get guideDisclaimer =>
      'This content is summarised from the Quran and Sunnah, the guidance of the Ministry of Hajj and Umrah, and scholars\' fatwas. For questions about your own case, ask trustworthy scholars.';

  @override
  String nextTitle(Object title) {
    return 'Next: $title';
  }

  @override
  String get fullDateFormat => 'EEEE, d MMMM yyyy';

  @override
  String translationSource(String source) {
    return 'Translation: $source';
  }

  @override
  String get arabicOnlyNotice =>
      'This content is in Arabic for now. Religious texts are translated only from trusted, reviewed sources, and more will come.';
}
