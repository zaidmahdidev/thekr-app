import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'l10n_ar.dart';
import 'l10n_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'ذِكر'**
  String get appName;

  /// No description provided for @timeAm.
  ///
  /// In ar, this message translates to:
  /// **'ص'**
  String get timeAm;

  /// No description provided for @timePm.
  ///
  /// In ar, this message translates to:
  /// **'م'**
  String get timePm;

  /// No description provided for @themeEmerald.
  ///
  /// In ar, this message translates to:
  /// **'الزمردي (الافتراضي)'**
  String get themeEmerald;

  /// No description provided for @themeDesert.
  ///
  /// In ar, this message translates to:
  /// **'الصحراوي الدافئ'**
  String get themeDesert;

  /// No description provided for @themeForest.
  ///
  /// In ar, this message translates to:
  /// **'الزيتي الهادئ'**
  String get themeForest;

  /// No description provided for @settingsMorningOn.
  ///
  /// In ar, this message translates to:
  /// **'تم تفعيل تذكير أذكار الصباح'**
  String get settingsMorningOn;

  /// No description provided for @settingsMorningOff.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء تذكير أذكار الصباح'**
  String get settingsMorningOff;

  /// No description provided for @settingsEveningOn.
  ///
  /// In ar, this message translates to:
  /// **'تم تفعيل تذكير أذكار المساء'**
  String get settingsEveningOn;

  /// No description provided for @settingsEveningOff.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء تذكير أذكار المساء'**
  String get settingsEveningOff;

  /// No description provided for @settingsKahfOn.
  ///
  /// In ar, this message translates to:
  /// **'تم تفعيل تذكير سورة الكهف'**
  String get settingsKahfOn;

  /// No description provided for @settingsKahfOff.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء تذكير سورة الكهف'**
  String get settingsKahfOff;

  /// No description provided for @settingsWirdOn.
  ///
  /// In ar, this message translates to:
  /// **'تم تفعيل تذكير الورد اليومي'**
  String get settingsWirdOn;

  /// No description provided for @settingsWirdOff.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء تذكير الورد اليومي'**
  String get settingsWirdOff;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @settingsLookSection.
  ///
  /// In ar, this message translates to:
  /// **'المظهر والتخصيص'**
  String get settingsLookSection;

  /// No description provided for @settingsDarkMode.
  ///
  /// In ar, this message translates to:
  /// **'الوضع الليلي'**
  String get settingsDarkMode;

  /// No description provided for @commonOn.
  ///
  /// In ar, this message translates to:
  /// **'مفعل'**
  String get commonOn;

  /// No description provided for @commonOff.
  ///
  /// In ar, this message translates to:
  /// **'متوقف'**
  String get commonOff;

  /// No description provided for @settingsAppColors.
  ///
  /// In ar, this message translates to:
  /// **'ألوان التطبيق'**
  String get settingsAppColors;

  /// No description provided for @settingsReadingFontSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم الخط في القراءة'**
  String get settingsReadingFontSize;

  /// No description provided for @settingsFontPoints.
  ///
  /// In ar, this message translates to:
  /// **'{size} نقطة'**
  String settingsFontPoints(int size);

  /// No description provided for @settingsHomeLayout.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب الشاشة الرئيسية'**
  String get settingsHomeLayout;

  /// No description provided for @settingsHomeLayoutHint.
  ///
  /// In ar, this message translates to:
  /// **'تحكم في مكان ظهور العناصر في الرئيسية'**
  String get settingsHomeLayoutHint;

  /// No description provided for @settingsShareCard.
  ///
  /// In ar, this message translates to:
  /// **'بطاقة المشاركة'**
  String get settingsShareCard;

  /// No description provided for @settingsShareCardHint.
  ///
  /// In ar, this message translates to:
  /// **'تخصيص شكل ومحتوى بطاقة المشاركة'**
  String get settingsShareCardHint;

  /// No description provided for @settingsMyAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'أذكاري الخاصة'**
  String get settingsMyAdhkar;

  /// No description provided for @settingsMyAdhkarHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف أذكارك الشخصية وشاركها'**
  String get settingsMyAdhkarHint;

  /// No description provided for @settingsAlertsSection.
  ///
  /// In ar, this message translates to:
  /// **'التنبيهات والأذان'**
  String get settingsAlertsSection;

  /// No description provided for @settingsPrayerAlerts.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه الصلوات'**
  String get settingsPrayerAlerts;

  /// No description provided for @settingsPrayerAlertsHint.
  ///
  /// In ar, this message translates to:
  /// **'تخصيص تنبيه الأذان لكل صلاة بشكل منفصل واختيار صوت المؤذن.'**
  String get settingsPrayerAlertsHint;

  /// No description provided for @duroodTitle.
  ///
  /// In ar, this message translates to:
  /// **'التذكير بالصلاة على النبي'**
  String get duroodTitle;

  /// No description provided for @reminderOff.
  ///
  /// In ar, this message translates to:
  /// **'التذكير متوقف'**
  String get reminderOff;

  /// No description provided for @duroodHalfHour.
  ///
  /// In ar, this message translates to:
  /// **'كل نصف ساعة'**
  String get duroodHalfHour;

  /// No description provided for @duroodHour.
  ///
  /// In ar, this message translates to:
  /// **'كل ساعة'**
  String get duroodHour;

  /// No description provided for @duroodFriday.
  ///
  /// In ar, this message translates to:
  /// **'يوم الجمعة فقط'**
  String get duroodFriday;

  /// No description provided for @duroodDaily.
  ///
  /// In ar, this message translates to:
  /// **'مرة يومياً'**
  String get duroodDaily;

  /// No description provided for @duroodEveryHours.
  ///
  /// In ar, this message translates to:
  /// **'كل {hours} ساعات'**
  String duroodEveryHours(int hours);

  /// No description provided for @morningAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'أذكار الصباح'**
  String get morningAdhkar;

  /// No description provided for @reminderDaily.
  ///
  /// In ar, this message translates to:
  /// **'تذكير يومي'**
  String get reminderDaily;

  /// No description provided for @eveningAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'أذكار المساء'**
  String get eveningAdhkar;

  /// No description provided for @settingsWirdReminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الورد اليومي'**
  String get settingsWirdReminder;

  /// No description provided for @settingsKahfReminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير سورة الكهف'**
  String get settingsKahfReminder;

  /// No description provided for @settingsKahfWhen.
  ///
  /// In ar, this message translates to:
  /// **'كل يوم جمعة صباحاً'**
  String get settingsKahfWhen;

  /// No description provided for @settingsSupportSection.
  ///
  /// In ar, this message translates to:
  /// **'الدعم والمعلومات'**
  String get settingsSupportSection;

  /// No description provided for @settingsRate.
  ///
  /// In ar, this message translates to:
  /// **'تقييم التطبيق'**
  String get settingsRate;

  /// No description provided for @settingsContact.
  ///
  /// In ar, this message translates to:
  /// **'تواصل معنا'**
  String get settingsContact;

  /// No description provided for @settingsContactMessage.
  ///
  /// In ar, this message translates to:
  /// **'السلام عليكم، لدي استفسار بخصوص تطبيق ذكر'**
  String get settingsContactMessage;

  /// No description provided for @settingsPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get settingsPrivacy;

  /// No description provided for @settingsShareApp.
  ///
  /// In ar, this message translates to:
  /// **'شارك التطبيق'**
  String get settingsShareApp;

  /// No description provided for @settingsMadeBy.
  ///
  /// In ar, this message translates to:
  /// **'تم التطوير بكل ❤️ بواسطة'**
  String get settingsMadeBy;

  /// No description provided for @settingsVersion.
  ///
  /// In ar, this message translates to:
  /// **'إصدار {version}'**
  String settingsVersion(String version);

  /// No description provided for @themeEmeraldHint.
  ///
  /// In ar, this message translates to:
  /// **'أناقة الزمرد مع لمسات ذهبية مشرقة'**
  String get themeEmeraldHint;

  /// No description provided for @themeDesertHint.
  ///
  /// In ar, this message translates to:
  /// **'دفء ألوان الصحراء والرمال الذهبية'**
  String get themeDesertHint;

  /// No description provided for @themeForestHint.
  ///
  /// In ar, this message translates to:
  /// **'سكينة الطبيعة بدرجات الزيتي والزيتوني'**
  String get themeForestHint;

  /// No description provided for @themePickHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر الطابع اللوني المفضل لواجهة التطبيق'**
  String get themePickHint;

  /// No description provided for @commonClose.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get commonClose;

  /// No description provided for @prayerTimes.
  ///
  /// In ar, this message translates to:
  /// **'مواقيت الصلاة'**
  String get prayerTimes;

  /// No description provided for @homeDailyInspiration.
  ///
  /// In ar, this message translates to:
  /// **'إلهامات يومية'**
  String get homeDailyInspiration;

  /// No description provided for @homeMainServices.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات الأساسية'**
  String get homeMainServices;

  /// No description provided for @homeTodayPrayers.
  ///
  /// In ar, this message translates to:
  /// **'صلواتك اليوم'**
  String get homeTodayPrayers;

  /// No description provided for @homeDynamicSections.
  ///
  /// In ar, this message translates to:
  /// **'أقسام متنوعة (الجمعة/الصيام)'**
  String get homeDynamicSections;

  /// No description provided for @shareTheApp.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة التطبيق'**
  String get shareTheApp;

  /// No description provided for @templateClassic.
  ///
  /// In ar, this message translates to:
  /// **'الكلاسيكي الهادئ'**
  String get templateClassic;

  /// No description provided for @templateLuxury.
  ///
  /// In ar, this message translates to:
  /// **'الداكن الفاخر'**
  String get templateLuxury;

  /// No description provided for @templateSpiritual.
  ///
  /// In ar, this message translates to:
  /// **'الروحاني الحديث'**
  String get templateSpiritual;

  /// No description provided for @templateEmerald.
  ///
  /// In ar, this message translates to:
  /// **'الزمردي'**
  String get templateEmerald;

  /// No description provided for @templateDawn.
  ///
  /// In ar, this message translates to:
  /// **'الفجر'**
  String get templateDawn;

  /// No description provided for @templateMinimal.
  ///
  /// In ar, this message translates to:
  /// **'البسيط'**
  String get templateMinimal;

  /// No description provided for @prayerFajr.
  ///
  /// In ar, this message translates to:
  /// **'الفجر'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In ar, this message translates to:
  /// **'الشروق'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In ar, this message translates to:
  /// **'الظهر'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In ar, this message translates to:
  /// **'العصر'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In ar, this message translates to:
  /// **'المغرب'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In ar, this message translates to:
  /// **'العشاء'**
  String get prayerIsha;

  /// No description provided for @ratioSquare.
  ///
  /// In ar, this message translates to:
  /// **'مربع'**
  String get ratioSquare;

  /// No description provided for @ratioPortrait.
  ///
  /// In ar, this message translates to:
  /// **'عمودي'**
  String get ratioPortrait;

  /// No description provided for @ratioStory.
  ///
  /// In ar, this message translates to:
  /// **'ستوري'**
  String get ratioStory;

  /// No description provided for @homeLayoutSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الترتيب'**
  String get homeLayoutSave;

  /// No description provided for @commonDefault.
  ///
  /// In ar, this message translates to:
  /// **'الافتراضي'**
  String get commonDefault;

  /// No description provided for @homeLayoutHint.
  ///
  /// In ar, this message translates to:
  /// **'قم بسحب العناصر وترتيبها حسب رغبتك، سيظهر هذا الترتيب في الشاشة الرئيسية.'**
  String get homeLayoutHint;

  /// No description provided for @shareTabText.
  ///
  /// In ar, this message translates to:
  /// **'النص'**
  String get shareTabText;

  /// No description provided for @shareTabTemplate.
  ///
  /// In ar, this message translates to:
  /// **'القالب'**
  String get shareTabTemplate;

  /// No description provided for @shareTabFormat.
  ///
  /// In ar, this message translates to:
  /// **'التنسيق'**
  String get shareTabFormat;

  /// No description provided for @shareDefaultSource.
  ///
  /// In ar, this message translates to:
  /// **'سورة البقرة - آية 152'**
  String get shareDefaultSource;

  /// No description provided for @shareWriteFirst.
  ///
  /// In ar, this message translates to:
  /// **'يرجى كتابة نص أولاً'**
  String get shareWriteFirst;

  /// No description provided for @textCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ النص'**
  String get textCopied;

  /// No description provided for @shareWriteHere.
  ///
  /// In ar, this message translates to:
  /// **'اكتب نصك هنا...'**
  String get shareWriteHere;

  /// No description provided for @copyText.
  ///
  /// In ar, this message translates to:
  /// **'نسخ النص'**
  String get copyText;

  /// No description provided for @shareAsText.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة كنص'**
  String get shareAsText;

  /// No description provided for @shareAsImage.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة كصورة'**
  String get shareAsImage;

  /// No description provided for @shareScanQr.
  ///
  /// In ar, this message translates to:
  /// **'امسح الكود لتحميل التطبيق'**
  String get shareScanQr;

  /// No description provided for @shareAppHint.
  ///
  /// In ar, this message translates to:
  /// **'انسخ الرابط أو شاركه مباشرة عبر تطبيقات التواصل الاجتماعي لنشر الخير'**
  String get shareAppHint;

  /// No description provided for @shareAppNow.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة التطبيق الآن'**
  String get shareAppNow;

  /// No description provided for @copyLink.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الرابط'**
  String get copyLink;

  /// No description provided for @shareLinkCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ رابط التطبيق'**
  String get shareLinkCopied;

  /// No description provided for @athanVoice.
  ///
  /// In ar, this message translates to:
  /// **'صوت المؤذن'**
  String get athanVoice;

  /// No description provided for @athanVoiceHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط ▶ للاستماع، واضغط على الصف لاختياره.'**
  String get athanVoiceHint;

  /// No description provided for @commonSelected.
  ///
  /// In ar, this message translates to:
  /// **'المختار'**
  String get commonSelected;

  /// No description provided for @commonStop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get commonStop;

  /// No description provided for @commonListen.
  ///
  /// In ar, this message translates to:
  /// **'استماع'**
  String get commonListen;

  /// No description provided for @duroodHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر معدل تكرار التذكير الذي يناسبك، الإشعارات ستعمل في الخلفية لتذكيرك دائماً.'**
  String get duroodHint;

  /// No description provided for @duroodThreeHours.
  ///
  /// In ar, this message translates to:
  /// **'كل 3 ساعات'**
  String get duroodThreeHours;

  /// No description provided for @duroodSixHours.
  ///
  /// In ar, this message translates to:
  /// **'كل 6 ساعات'**
  String get duroodSixHours;

  /// No description provided for @duroodStop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف التذكير'**
  String get duroodStop;

  /// No description provided for @fontDefaultValue.
  ///
  /// In ar, this message translates to:
  /// **'الافتراضي ({size})'**
  String fontDefaultValue(int size);

  /// No description provided for @commonDone.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get commonDone;

  /// No description provided for @shareImageShape.
  ///
  /// In ar, this message translates to:
  /// **'شكل الصورة'**
  String get shareImageShape;

  /// No description provided for @fontSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم الخط'**
  String get fontSize;

  /// No description provided for @shareShowSignature.
  ///
  /// In ar, this message translates to:
  /// **'إظهار توقيع التطبيق'**
  String get shareShowSignature;

  /// No description provided for @surahAyahRef.
  ///
  /// In ar, this message translates to:
  /// **'سورة {surah} - آية {ayah}'**
  String surahAyahRef(Object surah, Object ayah);

  /// No description provided for @shareRandomAyah.
  ///
  /// In ar, this message translates to:
  /// **'آية عشوائية'**
  String get shareRandomAyah;

  /// No description provided for @shareHadith.
  ///
  /// In ar, this message translates to:
  /// **'حديث'**
  String get shareHadith;

  /// No description provided for @shareDhikr.
  ///
  /// In ar, this message translates to:
  /// **'ذكر'**
  String get shareDhikr;

  /// No description provided for @shareTextHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب آية أو حديثاً أو خاطرة إيمانية...'**
  String get shareTextHint;

  /// No description provided for @shareSourceHint.
  ///
  /// In ar, this message translates to:
  /// **'المصدر (اختياري) مثل: سورة البقرة - آية 152'**
  String get shareSourceHint;

  /// No description provided for @accountUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة غير متاحة الآن، حاول لاحقاً'**
  String get accountUnavailable;

  /// No description provided for @accountSignInFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تسجيل الدخول، تأكد من الإنترنت وحاول مجدداً'**
  String get accountSignInFailed;

  /// No description provided for @accountMine.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get accountMine;

  /// No description provided for @accountSaveData.
  ///
  /// In ar, this message translates to:
  /// **'احفظ بياناتك'**
  String get accountSaveData;

  /// No description provided for @accountSaveDataHint.
  ///
  /// In ar, this message translates to:
  /// **'اختياري. تبقى أذكارك وتقدّمك معك على أي جهاز'**
  String get accountSaveDataHint;

  /// No description provided for @accountWelcome.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً بك'**
  String get accountWelcome;

  /// No description provided for @accountSignOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get accountSignOut;

  /// No description provided for @accountSignOutMessage.
  ///
  /// In ar, this message translates to:
  /// **'ستبقى بياناتك محفوظة على هذا الجهاز، ويمكنك الدخول مجدداً في أي وقت.'**
  String get accountSignOutMessage;

  /// No description provided for @accountDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف حسابي وبياناتي'**
  String get accountDelete;

  /// No description provided for @accountDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get accountDeleteConfirm;

  /// No description provided for @accountDeleteMessage.
  ///
  /// In ar, this message translates to:
  /// **'سيُحذف حسابك والنسخة المحفوظة في السحابة نهائياً، وتبقى بياناتك على هذا الجهاز. لا يمكن التراجع عن هذا.'**
  String get accountDeleteMessage;

  /// No description provided for @accountDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف حسابك وبياناتك السحابية'**
  String get accountDeleted;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حذف الحساب، حاول مجدداً'**
  String get accountDeleteFailed;

  /// No description provided for @accountBackup.
  ///
  /// In ar, this message translates to:
  /// **'النسخ الاحتياطي'**
  String get accountBackup;

  /// No description provided for @accountBackupNow.
  ///
  /// In ar, this message translates to:
  /// **'احفظ الآن'**
  String get accountBackupNow;

  /// No description provided for @accountAutoBackup.
  ///
  /// In ar, this message translates to:
  /// **'النسخ التلقائي'**
  String get accountAutoBackup;

  /// No description provided for @accountAutoBackupOn.
  ///
  /// In ar, this message translates to:
  /// **'عند فتح التطبيق وتركه'**
  String get accountAutoBackupOn;

  /// No description provided for @accountAutoBackupOff.
  ///
  /// In ar, this message translates to:
  /// **'متوقف، احفظ يدوياً عند الحاجة'**
  String get accountAutoBackupOff;

  /// No description provided for @accountSignOutHint.
  ///
  /// In ar, this message translates to:
  /// **'تبقى بياناتك على هذا الجهاز'**
  String get accountSignOutHint;

  /// No description provided for @accountDeleteHint.
  ///
  /// In ar, this message translates to:
  /// **'يحذف الحساب والنسخة السحابية نهائياً'**
  String get accountDeleteHint;

  /// No description provided for @syncSaving.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الحفظ…'**
  String get syncSaving;

  /// No description provided for @syncFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت المزامنة، سنحاول لاحقاً'**
  String get syncFailed;

  /// No description provided for @syncNever.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحفظ نسخة بعد'**
  String get syncNever;

  /// No description provided for @syncLast.
  ///
  /// In ar, this message translates to:
  /// **'آخر نسخة: {time}'**
  String syncLast(String time);

  /// No description provided for @syncDateFormat.
  ///
  /// In ar, this message translates to:
  /// **'d MMM، h:mm a'**
  String get syncDateFormat;

  /// No description provided for @accountGoogleSignIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول باستخدام Google'**
  String get accountGoogleSignIn;

  /// No description provided for @settingsLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اللغة · Language'**
  String get settingsLanguage;

  /// No description provided for @notifMorningTitle.
  ///
  /// In ar, this message translates to:
  /// **'🌅 أذكار الصباح'**
  String get notifMorningTitle;

  /// No description provided for @notifMorningBody.
  ///
  /// In ar, this message translates to:
  /// **'حان وقت أذكار الصباح، ابدأ يومك بذكر الله'**
  String get notifMorningBody;

  /// No description provided for @notifEveningTitle.
  ///
  /// In ar, this message translates to:
  /// **'🌙 أذكار المساء'**
  String get notifEveningTitle;

  /// No description provided for @notifEveningBody.
  ///
  /// In ar, this message translates to:
  /// **'حان وقت أذكار المساء، اختتم يومك بذكر الله'**
  String get notifEveningBody;

  /// No description provided for @notifKahfTitle.
  ///
  /// In ar, this message translates to:
  /// **'📖 سورة الكهف'**
  String get notifKahfTitle;

  /// No description provided for @notifKahfBody.
  ///
  /// In ar, this message translates to:
  /// **'يوم الجمعة، لا تنسَ قراءة سورة الكهف، نورٌ ما بين الجمعتين'**
  String get notifKahfBody;

  /// No description provided for @notifWirdTitle.
  ///
  /// In ar, this message translates to:
  /// **'📖 الورد اليومي'**
  String get notifWirdTitle;

  /// No description provided for @notifWirdBody.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بقراءة الورد اليومي من القرآن الكريم، اجعل لك نصيباً من كتاب الله'**
  String get notifWirdBody;

  /// No description provided for @notifPrayerTitle.
  ///
  /// In ar, this message translates to:
  /// **'صلاة {prayer}'**
  String notifPrayerTitle(String prayer);

  /// No description provided for @notifPrayerBody.
  ///
  /// In ar, this message translates to:
  /// **'حان الآن موعد صلاة {prayer}'**
  String notifPrayerBody(String prayer);

  /// No description provided for @notifDuroodBody.
  ///
  /// In ar, this message translates to:
  /// **'صلِّ على من بكى شوقاً لرؤيتك'**
  String get notifDuroodBody;

  /// No description provided for @shareSignatureCustom.
  ///
  /// In ar, this message translates to:
  /// **'ذكر مخصص عبر تطبيق {app}'**
  String shareSignatureCustom(String app);

  /// No description provided for @shareSignature.
  ///
  /// In ar, this message translates to:
  /// **'تمت المشاركة بواسطة تطبيق \"{app}\"'**
  String shareSignature(String app);

  /// No description provided for @shareSubject.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة من {app}'**
  String shareSubject(String app);

  /// No description provided for @shareError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء المشاركة'**
  String get shareError;

  /// No description provided for @cardSignatureCustom.
  ///
  /// In ar, this message translates to:
  /// **'نص مخصص بواسطة تطبيق {app}'**
  String cardSignatureCustom(String app);

  /// No description provided for @cardSignature.
  ///
  /// In ar, this message translates to:
  /// **'بواسطة تطبيق {app}'**
  String cardSignature(String app);

  /// No description provided for @appNameShort.
  ///
  /// In ar, this message translates to:
  /// **'ذكر'**
  String get appNameShort;

  /// No description provided for @shareAppMessage.
  ///
  /// In ar, this message translates to:
  /// **'حمّل تطبيق \"ذكر\" الآن، رفيقك في الأذكار والعبادات:\n{url}'**
  String shareAppMessage(String url);

  /// No description provided for @developerName.
  ///
  /// In ar, this message translates to:
  /// **'م.زيد مهدي'**
  String get developerName;

  /// No description provided for @commonCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get commonCancel;

  /// No description provided for @commonNew.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get commonNew;

  /// No description provided for @shareAsTextHint.
  ///
  /// In ar, this message translates to:
  /// **'نسخ النص أو مشاركته مباشرة'**
  String get shareAsTextHint;

  /// No description provided for @shareAsImageHint.
  ///
  /// In ar, this message translates to:
  /// **'توليد صورة احترافية'**
  String get shareAsImageHint;

  /// No description provided for @shareOptions.
  ///
  /// In ar, this message translates to:
  /// **'خيارات المشاركة'**
  String get shareOptions;

  /// No description provided for @commonCopy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get commonCopy;

  /// No description provided for @commonShare.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get commonShare;

  /// No description provided for @readMore.
  ///
  /// In ar, this message translates to:
  /// **'قراءة المزيد'**
  String get readMore;

  /// No description provided for @readLess.
  ///
  /// In ar, this message translates to:
  /// **' قراءة أقل'**
  String get readLess;

  /// No description provided for @thikrDone.
  ///
  /// In ar, this message translates to:
  /// **'تم بحمد الله'**
  String get thikrDone;

  /// No description provided for @ofTotal.
  ///
  /// In ar, this message translates to:
  /// **'من {total}'**
  String ofTotal(Object total);

  /// No description provided for @calcTitle.
  ///
  /// In ar, this message translates to:
  /// **'حساب المواقيت'**
  String get calcTitle;

  /// No description provided for @calcMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الحساب'**
  String get calcMethod;

  /// No description provided for @calcRamadanIsha.
  ///
  /// In ar, this message translates to:
  /// **'عشاء رمضان بعد 120 دقيقة'**
  String get calcRamadanIsha;

  /// No description provided for @calcRamadanIshaHint.
  ///
  /// In ar, this message translates to:
  /// **'يكون العشاء بعد المغرب بساعتين في رمضان، كما في التقويم الرسمي'**
  String get calcRamadanIshaHint;

  /// No description provided for @calcAsr.
  ///
  /// In ar, this message translates to:
  /// **'وقت العصر'**
  String get calcAsr;

  /// No description provided for @calcAdjust.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بالدقائق'**
  String get calcAdjust;

  /// No description provided for @calcAdjustHint.
  ///
  /// In ar, this message translates to:
  /// **'لمطابقة مسجدك: قدّم الوقت أو أخّره بدقائق قليلة.'**
  String get calcAdjustHint;

  /// No description provided for @calcHighLat.
  ///
  /// In ar, this message translates to:
  /// **'المناطق الشمالية'**
  String get calcHighLat;

  /// No description provided for @calcHighLatHint.
  ///
  /// In ar, this message translates to:
  /// **'للبلاد التي يقصر فيها الليل جداً في الصيف، فيضيع الفجر أو العشاء.'**
  String get calcHighLatHint;

  /// No description provided for @locationPermissionHint.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تفعيل صلاحية الموقع من إعدادات الهاتف'**
  String get locationPermissionHint;

  /// No description provided for @athanSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الأذان'**
  String get athanSettings;

  /// No description provided for @adjustEarlier.
  ///
  /// In ar, this message translates to:
  /// **'أبكر بدقيقة'**
  String get adjustEarlier;

  /// No description provided for @adjustLater.
  ///
  /// In ar, this message translates to:
  /// **'أخّر بدقيقة'**
  String get adjustLater;

  /// No description provided for @calcCustom.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات مخصّصة'**
  String get calcCustom;

  /// No description provided for @commonReset.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الضبط'**
  String get commonReset;

  /// No description provided for @locationUnset.
  ///
  /// In ar, this message translates to:
  /// **'موقعك غير محدد بعد، فعّل الموقع لتظهر أوقات مدينتك.'**
  String get locationUnset;

  /// No description provided for @locationOffSaved.
  ///
  /// In ar, this message translates to:
  /// **'خدمة الموقع غير مفعّلة، والأوقات حسب آخر موقع محفوظ في جهازك.'**
  String get locationOffSaved;

  /// No description provided for @locationTurnOn.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الموقع'**
  String get locationTurnOn;

  /// No description provided for @hijriMonthYear.
  ///
  /// In ar, this message translates to:
  /// **'{month} {year} هـ'**
  String hijriMonthYear(String month, Object year);

  /// No description provided for @hijriTwoMonths.
  ///
  /// In ar, this message translates to:
  /// **'{from} - {to} {year} هـ'**
  String hijriTwoMonths(String from, String to, Object year);

  /// No description provided for @hijriTwoYears.
  ///
  /// In ar, this message translates to:
  /// **'{from} {fromYear} - {to} {toYear} هـ'**
  String hijriTwoYears(String from, Object fromYear, String to, Object toYear);

  /// No description provided for @monthPrevious.
  ///
  /// In ar, this message translates to:
  /// **'الشهر السابق'**
  String get monthPrevious;

  /// No description provided for @gregorianMonthYear.
  ///
  /// In ar, this message translates to:
  /// **'{month} {year} م'**
  String gregorianMonthYear(String month, Object year);

  /// No description provided for @monthNext.
  ///
  /// In ar, this message translates to:
  /// **'الشهر التالي'**
  String get monthNext;

  /// No description provided for @backToToday.
  ///
  /// In ar, this message translates to:
  /// **'العودة لليوم'**
  String get backToToday;

  /// No description provided for @gregorian.
  ///
  /// In ar, this message translates to:
  /// **'ميلادي'**
  String get gregorian;

  /// No description provided for @hijri.
  ///
  /// In ar, this message translates to:
  /// **'هجري'**
  String get hijri;

  /// No description provided for @qiblaTitle.
  ///
  /// In ar, this message translates to:
  /// **'اتجاه القبلة'**
  String get qiblaTitle;

  /// No description provided for @commonRetry.
  ///
  /// In ar, this message translates to:
  /// **'أعد المحاولة'**
  String get commonRetry;

  /// No description provided for @locationDenied.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض إذن خدمة الموقع'**
  String get locationDenied;

  /// No description provided for @locationMustEnable.
  ///
  /// In ar, this message translates to:
  /// **'يجب تشغيل خدمة الموقع'**
  String get locationMustEnable;

  /// No description provided for @locationPleaseEnable.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء تمكين خدمة الموقع'**
  String get locationPleaseEnable;

  /// No description provided for @qiblaError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحديد الاتجاه، تأكد من الموقع والبوصلة'**
  String get qiblaError;

  /// No description provided for @qiblaFacing.
  ///
  /// In ar, this message translates to:
  /// **'أنت في اتجاه القبلة'**
  String get qiblaFacing;

  /// No description provided for @qiblaTurn.
  ///
  /// In ar, this message translates to:
  /// **'أدر هاتفك نحو الكعبة المشرفة'**
  String get qiblaTurn;

  /// No description provided for @qiblaFromNorth.
  ///
  /// In ar, this message translates to:
  /// **'{degrees}° عن الشمال'**
  String qiblaFromNorth(String degrees);

  /// No description provided for @qiblaCalibrate.
  ///
  /// In ar, this message translates to:
  /// **'البوصلة غير دقيقة، حرّك هاتفك على شكل ٨ لمعايرتها'**
  String get qiblaCalibrate;

  /// No description provided for @misbahaWriteFirst.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الذكر أولاً'**
  String get misbahaWriteFirst;

  /// No description provided for @misbahaLimit.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى الحد الأعلى ({max} أذكار)، احذف ذكراً أولاً'**
  String misbahaLimit(int max);

  /// No description provided for @misbahaExists.
  ///
  /// In ar, this message translates to:
  /// **'هذا الذكر موجود بالفعل'**
  String get misbahaExists;

  /// No description provided for @misbahaResetTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصفير العداد'**
  String get misbahaResetTitle;

  /// No description provided for @misbahaResetMessage.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد تصفير عدّاد هذا الذكر؟'**
  String get misbahaResetMessage;

  /// No description provided for @misbahaReset.
  ///
  /// In ar, this message translates to:
  /// **'تصفير'**
  String get misbahaReset;

  /// No description provided for @misbahaCompleted.
  ///
  /// In ar, this message translates to:
  /// **'أتممت {count} تسبيحة'**
  String misbahaCompleted(String count);

  /// No description provided for @misbahaTitle.
  ///
  /// In ar, this message translates to:
  /// **'المسبحة الإلكترونية'**
  String get misbahaTitle;

  /// No description provided for @misbahaTarget.
  ///
  /// In ar, this message translates to:
  /// **'الهدف {count}'**
  String misbahaTarget(String count);

  /// No description provided for @misbahaNoTarget.
  ///
  /// In ar, this message translates to:
  /// **'بدون هدف'**
  String get misbahaNoTarget;

  /// No description provided for @misbahaRoundTarget.
  ///
  /// In ar, this message translates to:
  /// **'هدف الجولة'**
  String get misbahaRoundTarget;

  /// No description provided for @misbahaAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ذكر'**
  String get misbahaAdd;

  /// No description provided for @misbahaAddHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: اللهم صلِّ على محمد'**
  String get misbahaAddHint;

  /// No description provided for @commonAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get commonAdd;

  /// No description provided for @misbahaTasbih.
  ///
  /// In ar, this message translates to:
  /// **'تسبيحة'**
  String get misbahaTasbih;

  /// No description provided for @misbahaDeleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الذكر'**
  String get misbahaDeleteTitle;

  /// No description provided for @misbahaDeleteMessage.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف «{dhikr}» وعدّاده؟'**
  String misbahaDeleteMessage(String dhikr);

  /// No description provided for @commonDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get commonDelete;

  /// No description provided for @misbahaPick.
  ///
  /// In ar, this message translates to:
  /// **'اختر الذكر'**
  String get misbahaPick;

  /// No description provided for @misbahaAddCustom.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ذكر خاص'**
  String get misbahaAddCustom;

  /// No description provided for @misbahaLimitShort.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى الحد الأعلى'**
  String get misbahaLimitShort;

  /// No description provided for @commonConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get commonConfirm;

  /// No description provided for @commonCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم النسخ'**
  String get commonCopied;

  /// No description provided for @calcMethodUmmAlQura.
  ///
  /// In ar, this message translates to:
  /// **'أم القرى (مكة المكرمة)'**
  String get calcMethodUmmAlQura;

  /// No description provided for @calcMethodUmmAlQuraDetail.
  ///
  /// In ar, this message translates to:
  /// **'الفجر 18.5° والعشاء بعد المغرب بـ 90 دقيقة'**
  String get calcMethodUmmAlQuraDetail;

  /// No description provided for @calcMethodMuslimWorldLeague.
  ///
  /// In ar, this message translates to:
  /// **'رابطة العالم الإسلامي'**
  String get calcMethodMuslimWorldLeague;

  /// No description provided for @calcMethodMuslimWorldLeagueDetail.
  ///
  /// In ar, this message translates to:
  /// **'الفجر 18° والعشاء 17°'**
  String get calcMethodMuslimWorldLeagueDetail;

  /// No description provided for @calcMethodEgyptian.
  ///
  /// In ar, this message translates to:
  /// **'الهيئة المصرية العامة للمساحة'**
  String get calcMethodEgyptian;

  /// No description provided for @calcMethodEgyptianDetail.
  ///
  /// In ar, this message translates to:
  /// **'الفجر 19.5° والعشاء 17.5°'**
  String get calcMethodEgyptianDetail;

  /// No description provided for @calcMethodKarachi.
  ///
  /// In ar, this message translates to:
  /// **'جامعة العلوم الإسلامية - كراتشي'**
  String get calcMethodKarachi;

  /// No description provided for @calcMethodKarachiDetail.
  ///
  /// In ar, this message translates to:
  /// **'الفجر 18° والعشاء 18°'**
  String get calcMethodKarachiDetail;

  /// No description provided for @calcMethodNorthAmerica.
  ///
  /// In ar, this message translates to:
  /// **'أمريكا الشمالية (ISNA)'**
  String get calcMethodNorthAmerica;

  /// No description provided for @calcMethodNorthAmericaDetail.
  ///
  /// In ar, this message translates to:
  /// **'الفجر 15° والعشاء 15°'**
  String get calcMethodNorthAmericaDetail;

  /// No description provided for @calcMethodDubai.
  ///
  /// In ar, this message translates to:
  /// **'دبي'**
  String get calcMethodDubai;

  /// No description provided for @calcMethodDubaiDetail.
  ///
  /// In ar, this message translates to:
  /// **'الفجر 18.2° والعشاء 18.2°'**
  String get calcMethodDubaiDetail;

  /// No description provided for @calcMethodKuwait.
  ///
  /// In ar, this message translates to:
  /// **'الكويت'**
  String get calcMethodKuwait;

  /// No description provided for @calcMethodKuwaitDetail.
  ///
  /// In ar, this message translates to:
  /// **'الفجر 18° والعشاء 17.5°'**
  String get calcMethodKuwaitDetail;

  /// No description provided for @calcMethodQatar.
  ///
  /// In ar, this message translates to:
  /// **'قطر'**
  String get calcMethodQatar;

  /// No description provided for @calcMethodQatarDetail.
  ///
  /// In ar, this message translates to:
  /// **'الفجر 18° والعشاء بعد المغرب بـ 90 دقيقة'**
  String get calcMethodQatarDetail;

  /// No description provided for @calcMethodSingapore.
  ///
  /// In ar, this message translates to:
  /// **'سنغافورة'**
  String get calcMethodSingapore;

  /// No description provided for @calcMethodSingaporeDetail.
  ///
  /// In ar, this message translates to:
  /// **'الفجر 20° والعشاء 18°'**
  String get calcMethodSingaporeDetail;

  /// No description provided for @calcMethodTurkey.
  ///
  /// In ar, this message translates to:
  /// **'تركيا (رئاسة الشؤون الدينية)'**
  String get calcMethodTurkey;

  /// No description provided for @calcMethodTurkeyDetail.
  ///
  /// In ar, this message translates to:
  /// **'الفجر 18° والعشاء 17°'**
  String get calcMethodTurkeyDetail;

  /// No description provided for @calcMethodTehran.
  ///
  /// In ar, this message translates to:
  /// **'طهران (معهد الجيوفيزياء)'**
  String get calcMethodTehran;

  /// No description provided for @calcMethodTehranDetail.
  ///
  /// In ar, this message translates to:
  /// **'الفجر 17.7° والعشاء 14° والمغرب 4.5°'**
  String get calcMethodTehranDetail;

  /// No description provided for @calcMethodMoonSighting.
  ///
  /// In ar, this message translates to:
  /// **'لجنة رؤية الهلال'**
  String get calcMethodMoonSighting;

  /// No description provided for @calcMethodMoonSightingDetail.
  ///
  /// In ar, this message translates to:
  /// **'الفجر 18° والعشاء 18°'**
  String get calcMethodMoonSightingDetail;

  /// No description provided for @asrMadhabJumhur.
  ///
  /// In ar, this message translates to:
  /// **'الجمهور'**
  String get asrMadhabJumhur;

  /// No description provided for @asrMadhabJumhurDetail.
  ///
  /// In ar, this message translates to:
  /// **'الشافعي والمالكي والحنبلي: ظل الشيء مثله'**
  String get asrMadhabJumhurDetail;

  /// No description provided for @asrMadhabHanafi.
  ///
  /// In ar, this message translates to:
  /// **'الحنفي'**
  String get asrMadhabHanafi;

  /// No description provided for @asrMadhabHanafiDetail.
  ///
  /// In ar, this message translates to:
  /// **'ظل الشيء مثليه، فيتأخر وقت العصر'**
  String get asrMadhabHanafiDetail;

  /// No description provided for @highLatMiddleOfNight.
  ///
  /// In ar, this message translates to:
  /// **'منتصف الليل'**
  String get highLatMiddleOfNight;

  /// No description provided for @highLatMiddleOfNightDetail.
  ///
  /// In ar, this message translates to:
  /// **'الفجر والعشاء لا يتجاوزان منتصف الليل'**
  String get highLatMiddleOfNightDetail;

  /// No description provided for @highLatSeventhOfNight.
  ///
  /// In ar, this message translates to:
  /// **'سُبع الليل'**
  String get highLatSeventhOfNight;

  /// No description provided for @highLatSeventhOfNightDetail.
  ///
  /// In ar, this message translates to:
  /// **'يُحدَّد بسُبع الليل من أوله وآخره'**
  String get highLatSeventhOfNightDetail;

  /// No description provided for @highLatTwilightAngle.
  ///
  /// In ar, this message translates to:
  /// **'زاوية الشفق'**
  String get highLatTwilightAngle;

  /// No description provided for @highLatTwilightAngleDetail.
  ///
  /// In ar, this message translates to:
  /// **'نسبة الزاوية إلى 60° من الليل'**
  String get highLatTwilightAngleDetail;

  /// No description provided for @beadWood.
  ///
  /// In ar, this message translates to:
  /// **'خشبي'**
  String get beadWood;

  /// No description provided for @beadAmber.
  ///
  /// In ar, this message translates to:
  /// **'كهرماني'**
  String get beadAmber;

  /// No description provided for @beadEmerald.
  ///
  /// In ar, this message translates to:
  /// **'زمردي'**
  String get beadEmerald;

  /// No description provided for @beadRuby.
  ///
  /// In ar, this message translates to:
  /// **'ياقوتي'**
  String get beadRuby;

  /// No description provided for @beadOnyx.
  ///
  /// In ar, this message translates to:
  /// **'عقيق أسود'**
  String get beadOnyx;

  /// No description provided for @beadSilver.
  ///
  /// In ar, this message translates to:
  /// **'فضي'**
  String get beadSilver;

  /// No description provided for @ayahOfDay.
  ///
  /// In ar, this message translates to:
  /// **'آية اليوم'**
  String get ayahOfDay;

  /// No description provided for @hadithOfDay.
  ///
  /// In ar, this message translates to:
  /// **'حديث اليوم'**
  String get hadithOfDay;

  /// No description provided for @dhikrOfDay.
  ///
  /// In ar, this message translates to:
  /// **'ذكر اليوم'**
  String get dhikrOfDay;

  /// No description provided for @locationFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحديد موقعك، تأكد من تشغيل الموقع وحاول مجدداً'**
  String get locationFailed;

  /// No description provided for @homeRemaining.
  ///
  /// In ar, this message translates to:
  /// **'متبقي {time} على صلاة {prayer}'**
  String homeRemaining(String time, String prayer);

  /// No description provided for @gregorianDate.
  ///
  /// In ar, this message translates to:
  /// **'{day} {month} {year} م'**
  String gregorianDate(int day, String month, int year);

  /// No description provided for @hijriDate.
  ///
  /// In ar, this message translates to:
  /// **'{day} {month} {year} هـ'**
  String hijriDate(int day, String month, int year);

  /// No description provided for @locationSetMine.
  ///
  /// In ar, this message translates to:
  /// **'تحديد موقعي'**
  String get locationSetMine;

  /// No description provided for @pressAgainToExit.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مرة أخرى للخروج'**
  String get pressAgainToExit;

  /// No description provided for @fridaySunan.
  ///
  /// In ar, this message translates to:
  /// **'سنن يوم الجمعة'**
  String get fridaySunan;

  /// No description provided for @fridayLight.
  ///
  /// In ar, this message translates to:
  /// **'نور ما بين الجمعتين'**
  String get fridayLight;

  /// No description provided for @fridayKahf.
  ///
  /// In ar, this message translates to:
  /// **'قراءة سورة الكهف'**
  String get fridayKahf;

  /// No description provided for @fridaySalawat.
  ///
  /// In ar, this message translates to:
  /// **'كثرة الصلاة على النبي ﷺ'**
  String get fridaySalawat;

  /// No description provided for @fridayGhusl.
  ///
  /// In ar, this message translates to:
  /// **'الاغتسال والتطيب'**
  String get fridayGhusl;

  /// No description provided for @fridayHour.
  ///
  /// In ar, this message translates to:
  /// **'ساعة الاستجابة'**
  String get fridayHour;

  /// No description provided for @monday.
  ///
  /// In ar, this message translates to:
  /// **'الاثنين'**
  String get monday;

  /// No description provided for @thursday.
  ///
  /// In ar, this message translates to:
  /// **'الخميس'**
  String get thursday;

  /// No description provided for @fastTomorrow.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بصيام غدٍ'**
  String get fastTomorrow;

  /// No description provided for @fastDay.
  ///
  /// In ar, this message translates to:
  /// **'صيام يوم {day}'**
  String fastDay(String day);

  /// No description provided for @fastHadith.
  ///
  /// In ar, this message translates to:
  /// **'عن النبي ﷺ قال: \"تُعْرَضُ الأعمالُ يومَ الاثنين والخميس، فَأُحِبُّ أَنْ يُعْرَضَ عَملي وأنا صائم\".'**
  String get fastHadith;

  /// No description provided for @featureQuran.
  ///
  /// In ar, this message translates to:
  /// **'القرآن الكريم'**
  String get featureQuran;

  /// No description provided for @featureAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'الأذكار'**
  String get featureAdhkar;

  /// No description provided for @featureHisn.
  ///
  /// In ar, this message translates to:
  /// **'حصن المسلم'**
  String get featureHisn;

  /// No description provided for @featureNawawi.
  ///
  /// In ar, this message translates to:
  /// **'الأربعين النووية'**
  String get featureNawawi;

  /// No description provided for @featureNames.
  ///
  /// In ar, this message translates to:
  /// **'أسماء الله'**
  String get featureNames;

  /// No description provided for @featureQibla.
  ///
  /// In ar, this message translates to:
  /// **'القبلة'**
  String get featureQibla;

  /// No description provided for @featureProphets.
  ///
  /// In ar, this message translates to:
  /// **'قصص الأنبياء'**
  String get featureProphets;

  /// No description provided for @featureMisbaha.
  ///
  /// In ar, this message translates to:
  /// **'المسبحة الالكترونية'**
  String get featureMisbaha;

  /// No description provided for @featureLive.
  ///
  /// In ar, this message translates to:
  /// **'بث مباشر'**
  String get featureLive;

  /// No description provided for @featureRadio.
  ///
  /// In ar, this message translates to:
  /// **'الإذاعة'**
  String get featureRadio;

  /// No description provided for @featureUmrah.
  ///
  /// In ar, this message translates to:
  /// **'دليل المعتمر'**
  String get featureUmrah;

  /// No description provided for @featureCalendar.
  ///
  /// In ar, this message translates to:
  /// **'التقويم الإسلامي'**
  String get featureCalendar;

  /// No description provided for @featureTracker.
  ///
  /// In ar, this message translates to:
  /// **'متتبع العبادات'**
  String get featureTracker;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً إن شاء الله'**
  String get comingSoon;

  /// No description provided for @habitsAllDone.
  ///
  /// In ar, this message translates to:
  /// **'أتممتَ صلواتك، تقبّل الله'**
  String get habitsAllDone;

  /// No description provided for @habitsLog.
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get habitsLog;

  /// No description provided for @xOfY.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total}'**
  String xOfY(String done, String total);

  /// No description provided for @sourceWithPage.
  ///
  /// In ar, this message translates to:
  /// **'{source} - صفحة {page}'**
  String sourceWithPage(String source, Object page);

  /// No description provided for @locationAllow.
  ///
  /// In ar, this message translates to:
  /// **'سماح للموقع'**
  String get locationAllow;

  /// No description provided for @shareCardTitle.
  ///
  /// In ar, this message translates to:
  /// **'الدال على الخير كفاعله'**
  String get shareCardTitle;

  /// No description provided for @shareCardHint.
  ///
  /// In ar, this message translates to:
  /// **'شارك التطبيق ليكون صدقة جارية لك ولنا'**
  String get shareCardHint;

  /// No description provided for @shareVerb.
  ///
  /// In ar, this message translates to:
  /// **'شارك'**
  String get shareVerb;

  /// No description provided for @athanPerPrayer.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الأذان لكل صلاة'**
  String get athanPerPrayer;

  /// No description provided for @fajrPrayer.
  ///
  /// In ar, this message translates to:
  /// **'صلاة الفجر'**
  String get fajrPrayer;

  /// No description provided for @dhuhrPrayer.
  ///
  /// In ar, this message translates to:
  /// **'صلاة الظهر'**
  String get dhuhrPrayer;

  /// No description provided for @asrPrayer.
  ///
  /// In ar, this message translates to:
  /// **'صلاة العصر'**
  String get asrPrayer;

  /// No description provided for @maghribPrayer.
  ///
  /// In ar, this message translates to:
  /// **'صلاة المغرب'**
  String get maghribPrayer;

  /// No description provided for @ishaPrayer.
  ///
  /// In ar, this message translates to:
  /// **'صلاة العشاء'**
  String get ishaPrayer;

  /// No description provided for @collectionKindMultiple.
  ///
  /// In ar, this message translates to:
  /// **'متعدد'**
  String get collectionKindMultiple;

  /// No description provided for @collectionKindMultipleHint.
  ///
  /// In ar, this message translates to:
  /// **'مجموعة آيات تجمعها للتدبر أو الحفظ أو التصنيف، وتبقى كلها محفوظة.'**
  String get collectionKindMultipleHint;

  /// No description provided for @collectionKindSingle.
  ///
  /// In ar, this message translates to:
  /// **'فردي'**
  String get collectionKindSingle;

  /// No description provided for @collectionKindSingleHint.
  ///
  /// In ar, this message translates to:
  /// **'موضع واحد ينتقل معك، مثل «وصلت هنا»: إضافة آية تنقل العلامة إليها.'**
  String get collectionKindSingleHint;

  /// No description provided for @colorBlue.
  ///
  /// In ar, this message translates to:
  /// **'أزرق'**
  String get colorBlue;

  /// No description provided for @colorOrange.
  ///
  /// In ar, this message translates to:
  /// **'برتقالي'**
  String get colorOrange;

  /// No description provided for @colorGrey.
  ///
  /// In ar, this message translates to:
  /// **'رمادي'**
  String get colorGrey;

  /// No description provided for @colorRed.
  ///
  /// In ar, this message translates to:
  /// **'أحمر'**
  String get colorRed;

  /// No description provided for @colorGreen.
  ///
  /// In ar, this message translates to:
  /// **'أخضر'**
  String get colorGreen;

  /// No description provided for @khatmaSplitPages.
  ///
  /// In ar, this message translates to:
  /// **'بالصفحات'**
  String get khatmaSplitPages;

  /// No description provided for @khatmaSplitPagesHint.
  ///
  /// In ar, this message translates to:
  /// **'عدد متساوٍ من الصفحات كل يوم'**
  String get khatmaSplitPagesHint;

  /// No description provided for @khatmaSplitQuarters.
  ///
  /// In ar, this message translates to:
  /// **'على الأرباع'**
  String get khatmaSplitQuarters;

  /// No description provided for @khatmaSplitQuartersHint.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي الورد عند نهاية ربع الحزب'**
  String get khatmaSplitQuartersHint;

  /// No description provided for @khatmaCatchUpRedistribute.
  ///
  /// In ar, this message translates to:
  /// **'إعادة توزيع'**
  String get khatmaCatchUpRedistribute;

  /// No description provided for @khatmaCatchUpRedistributeHint.
  ///
  /// In ar, this message translates to:
  /// **'يُقسَّم الباقي على الأيام المتبقية ويبقى موعد الختم'**
  String get khatmaCatchUpRedistributeHint;

  /// No description provided for @khatmaCatchUpExtend.
  ///
  /// In ar, this message translates to:
  /// **'تمديد'**
  String get khatmaCatchUpExtend;

  /// No description provided for @khatmaCatchUpExtendHint.
  ///
  /// In ar, this message translates to:
  /// **'يبقى الورد اليومي كما هو ويتأخر موعد الختم'**
  String get khatmaCatchUpExtendHint;

  /// No description provided for @mistakeHaraka.
  ///
  /// In ar, this message translates to:
  /// **'حركة'**
  String get mistakeHaraka;

  /// No description provided for @mistakeLetter.
  ///
  /// In ar, this message translates to:
  /// **'حرف'**
  String get mistakeLetter;

  /// No description provided for @mistakeWord.
  ///
  /// In ar, this message translates to:
  /// **'كلمة'**
  String get mistakeWord;

  /// No description provided for @mistakeTajweed.
  ///
  /// In ar, this message translates to:
  /// **'تجويد'**
  String get mistakeTajweed;

  /// No description provided for @mistakeForgot.
  ///
  /// In ar, this message translates to:
  /// **'نسيان'**
  String get mistakeForgot;

  /// No description provided for @mistakeStop.
  ///
  /// In ar, this message translates to:
  /// **'وقف وابتداء'**
  String get mistakeStop;

  /// No description provided for @readingThemeCream.
  ///
  /// In ar, this message translates to:
  /// **'كريمي'**
  String get readingThemeCream;

  /// No description provided for @readingThemeGreen.
  ///
  /// In ar, this message translates to:
  /// **'أخضر'**
  String get readingThemeGreen;

  /// No description provided for @readingThemeSepia.
  ///
  /// In ar, this message translates to:
  /// **'ورقي'**
  String get readingThemeSepia;

  /// No description provided for @readingThemeDark.
  ///
  /// In ar, this message translates to:
  /// **'ليلي'**
  String get readingThemeDark;

  /// No description provided for @readingThemeMidnight.
  ///
  /// In ar, this message translates to:
  /// **'كحلي'**
  String get readingThemeMidnight;

  /// No description provided for @tasmeeModeTasmee.
  ///
  /// In ar, this message translates to:
  /// **'تسميع'**
  String get tasmeeModeTasmee;

  /// No description provided for @tasmeeModeTasmeeHint.
  ///
  /// In ar, this message translates to:
  /// **'الكلمات مخفية وتظهر مع التلاوة'**
  String get tasmeeModeTasmeeHint;

  /// No description provided for @tasmeeModeCorrector.
  ///
  /// In ar, this message translates to:
  /// **'مصحّح'**
  String get tasmeeModeCorrector;

  /// No description provided for @tasmeeModeCorrectorHint.
  ///
  /// In ar, this message translates to:
  /// **'الكلمات ظاهرة ويُنبَّه على الخطأ'**
  String get tasmeeModeCorrectorHint;

  /// No description provided for @tasmeeModeTeacher.
  ///
  /// In ar, this message translates to:
  /// **'معلّم'**
  String get tasmeeModeTeacher;

  /// No description provided for @tasmeeModeTeacherHint.
  ///
  /// In ar, this message translates to:
  /// **'يتلو القارئ الآية ثم تعيدها بعده'**
  String get tasmeeModeTeacherHint;

  /// No description provided for @tasmeeMistakePronunciation.
  ///
  /// In ar, this message translates to:
  /// **'نطق'**
  String get tasmeeMistakePronunciation;

  /// No description provided for @tasmeeMistakeTashkeel.
  ///
  /// In ar, this message translates to:
  /// **'تشكيل'**
  String get tasmeeMistakeTashkeel;

  /// No description provided for @tasmeeMistakeTajweed.
  ///
  /// In ar, this message translates to:
  /// **'تجويد'**
  String get tasmeeMistakeTajweed;

  /// No description provided for @wordInfoMeaning.
  ///
  /// In ar, this message translates to:
  /// **'المعنى'**
  String get wordInfoMeaning;

  /// No description provided for @wordInfoTasreef.
  ///
  /// In ar, this message translates to:
  /// **'التصريف'**
  String get wordInfoTasreef;

  /// No description provided for @wordInfoEerab.
  ///
  /// In ar, this message translates to:
  /// **'الإعراب'**
  String get wordInfoEerab;

  /// No description provided for @wordInfoRecitations.
  ///
  /// In ar, this message translates to:
  /// **'القراءات'**
  String get wordInfoRecitations;

  /// No description provided for @surahSectionIntro.
  ///
  /// In ar, this message translates to:
  /// **'نبذة عنها'**
  String get surahSectionIntro;

  /// No description provided for @surahSectionNames.
  ///
  /// In ar, this message translates to:
  /// **'أسماؤها'**
  String get surahSectionNames;

  /// No description provided for @surahSectionPurposes.
  ///
  /// In ar, this message translates to:
  /// **'مقاصدها'**
  String get surahSectionPurposes;

  /// No description provided for @surahSectionTopics.
  ///
  /// In ar, this message translates to:
  /// **'موضوعاتها'**
  String get surahSectionTopics;

  /// No description provided for @surahSectionRevelation.
  ///
  /// In ar, this message translates to:
  /// **'أسباب نزولها'**
  String get surahSectionRevelation;

  /// No description provided for @surahSectionGrace.
  ///
  /// In ar, this message translates to:
  /// **'فضلها'**
  String get surahSectionGrace;

  /// No description provided for @surahSectionProphet.
  ///
  /// In ar, this message translates to:
  /// **'من هدي النبي ﷺ فيها'**
  String get surahSectionProphet;

  /// No description provided for @reciterMurattal.
  ///
  /// In ar, this message translates to:
  /// **'مرتل'**
  String get reciterMurattal;

  /// No description provided for @reciterMujawwad.
  ///
  /// In ar, this message translates to:
  /// **'مجود'**
  String get reciterMujawwad;

  /// No description provided for @reciterMuallim.
  ///
  /// In ar, this message translates to:
  /// **'المصحف المعلم'**
  String get reciterMuallim;

  /// No description provided for @tajweedLazimShort.
  ///
  /// In ar, this message translates to:
  /// **'مدّ ٦'**
  String get tajweedLazimShort;

  /// No description provided for @tajweedLazimTitle.
  ///
  /// In ar, this message translates to:
  /// **'مدّ لازم: ست حركات'**
  String get tajweedLazimTitle;

  /// No description provided for @tajweedLazimHint.
  ///
  /// In ar, this message translates to:
  /// **'حرف مدّ بعده سكون لازم.'**
  String get tajweedLazimHint;

  /// No description provided for @tajweedMuttasilShort.
  ///
  /// In ar, this message translates to:
  /// **'مدّ ٤–٥'**
  String get tajweedMuttasilShort;

  /// No description provided for @tajweedMuttasilTitle.
  ///
  /// In ar, this message translates to:
  /// **'مدّ متصل أو منفصل: أربع أو خمس حركات'**
  String get tajweedMuttasilTitle;

  /// No description provided for @tajweedMuttasilHint.
  ///
  /// In ar, this message translates to:
  /// **'حرف مدّ بعده همزة، في الكلمة نفسها (متصل) أو في أول التي تليها (منفصل).'**
  String get tajweedMuttasilHint;

  /// No description provided for @tajweedJaizShort.
  ///
  /// In ar, this message translates to:
  /// **'مدّ ٢–٤–٦'**
  String get tajweedJaizShort;

  /// No description provided for @tajweedJaizTitle.
  ///
  /// In ar, this message translates to:
  /// **'مدّ جائز: حركتان أو أربع أو ست'**
  String get tajweedJaizTitle;

  /// No description provided for @tajweedJaizHint.
  ///
  /// In ar, this message translates to:
  /// **'كالمدّ العارض للسكون عند الوقف على آخر الكلمة.'**
  String get tajweedJaizHint;

  /// No description provided for @tajweedTwoShort.
  ///
  /// In ar, this message translates to:
  /// **'مدّ ٢'**
  String get tajweedTwoShort;

  /// No description provided for @tajweedTwoTitle.
  ///
  /// In ar, this message translates to:
  /// **'مدّ حركتان'**
  String get tajweedTwoTitle;

  /// No description provided for @tajweedTwoHint.
  ///
  /// In ar, this message translates to:
  /// **'يُمدّ الحرف بمقدار حركتين.'**
  String get tajweedTwoHint;

  /// No description provided for @tajweedGhunnaShort.
  ///
  /// In ar, this message translates to:
  /// **'غُنّة'**
  String get tajweedGhunnaShort;

  /// No description provided for @tajweedGhunnaTitle.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء ومواضع الغُنّة'**
  String get tajweedGhunnaTitle;

  /// No description provided for @tajweedGhunnaHint.
  ///
  /// In ar, this message translates to:
  /// **'صوت من الأنف بمقدار حركتين، كالنون والميم المشدّدتين والإخفاء.'**
  String get tajweedGhunnaHint;

  /// No description provided for @tajweedQalqalaShort.
  ///
  /// In ar, this message translates to:
  /// **'قلقلة'**
  String get tajweedQalqalaShort;

  /// No description provided for @tajweedQalqalaTitle.
  ///
  /// In ar, this message translates to:
  /// **'قلقلة'**
  String get tajweedQalqalaTitle;

  /// No description provided for @tajweedQalqalaHint.
  ///
  /// In ar, this message translates to:
  /// **'نبرة في الصوت عند النطق بأحد حروف «قطب جد» ساكنًا.'**
  String get tajweedQalqalaHint;

  /// No description provided for @tajweedTafkhimShort.
  ///
  /// In ar, this message translates to:
  /// **'تفخيم'**
  String get tajweedTafkhimShort;

  /// No description provided for @tajweedTafkhimTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفخيم'**
  String get tajweedTafkhimTitle;

  /// No description provided for @tajweedTafkhimHint.
  ///
  /// In ar, this message translates to:
  /// **'حرف يُنطق بصوت ممتلئ مفخَّم.'**
  String get tajweedTafkhimHint;

  /// No description provided for @tajweedSilentShort.
  ///
  /// In ar, this message translates to:
  /// **'لا يُلفظ'**
  String get tajweedSilentShort;

  /// No description provided for @tajweedSilentTitle.
  ///
  /// In ar, this message translates to:
  /// **'إدغام، وما لا يُلفظ'**
  String get tajweedSilentTitle;

  /// No description provided for @tajweedSilentHint.
  ///
  /// In ar, this message translates to:
  /// **'حرف يُكتب ولا يُنطق، كهمزة الوصل واللام الشمسية، أو يُدغم فيما بعده.'**
  String get tajweedSilentHint;

  /// No description provided for @tasmeeErrMic.
  ///
  /// In ar, this message translates to:
  /// **'اسمح للتطبيق باستخدام الميكروفون من إعدادات الجهاز ثم أعد المحاولة'**
  String get tasmeeErrMic;

  /// No description provided for @tasmeeErrNoSound.
  ///
  /// In ar, this message translates to:
  /// **'لم يصل صوت من الميكروفون، تأكّد من السماح للتطبيق باستخدامه'**
  String get tasmeeErrNoSound;

  /// No description provided for @tasmeeErrDownload.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تنزيل نموذج التسميع، تحقّق من الاتصال وحاول مجددًا'**
  String get tasmeeErrDownload;

  /// No description provided for @tasmeeErrInit.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تجهيز محرّك التسميع، حاول مجددًا'**
  String get tasmeeErrInit;

  /// No description provided for @tasmeeErrEval.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تقييم التلاوة، أعد المحاولة'**
  String get tasmeeErrEval;

  /// No description provided for @tasmeeErrRecord.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر بدء التسجيل، تأكّد من إذن الميكروفون وحاول مجددًا'**
  String get tasmeeErrRecord;

  /// No description provided for @tasmeeErrPage.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تجهيز هذه الصفحة للتسميع، حاول بعد لحظات'**
  String get tasmeeErrPage;

  /// No description provided for @tasmeeErrNoServer.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عنوان خادم التسميع من الإعدادات قبل البدء'**
  String get tasmeeErrNoServer;

  /// No description provided for @tasmeeErrServer.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الوصول إلى خادم التسميع، تحقّق من العنوان والاتصال'**
  String get tasmeeErrServer;

  /// No description provided for @tasmeeErrGeneric.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إكمال التسميع، حاول مجددًا'**
  String get tasmeeErrGeneric;

  /// No description provided for @tasmeeErrUnclear.
  ///
  /// In ar, this message translates to:
  /// **'لم نتمكّن من تمييز التلاوة، اقرأ بصوت أوضح وقرّب الهاتف منك'**
  String get tasmeeErrUnclear;

  /// No description provided for @notifKhatmaBody.
  ///
  /// In ar, this message translates to:
  /// **'حان وقت وردك اليوم من القرآن الكريم'**
  String get notifKhatmaBody;

  /// No description provided for @qCouldNotPlayTheRecitation.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تشغيل التلاوة، تحقّق من الاتصال بالإنترنت'**
  String get qCouldNotPlayTheRecitation;

  /// No description provided for @qLastRead.
  ///
  /// In ar, this message translates to:
  /// **'آخر قراءة'**
  String get qLastRead;

  /// No description provided for @qKhatma.
  ///
  /// In ar, this message translates to:
  /// **'ختمة'**
  String get qKhatma;

  /// No description provided for @qHorizontal.
  ///
  /// In ar, this message translates to:
  /// **'أفقي'**
  String get qHorizontal;

  /// No description provided for @qGoToVerse.
  ///
  /// In ar, this message translates to:
  /// **'انتقل إلى آية'**
  String get qGoToVerse;

  /// No description provided for @qListen.
  ///
  /// In ar, this message translates to:
  /// **'الاستماع'**
  String get qListen;

  /// No description provided for @qPlay.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل'**
  String get qPlay;

  /// No description provided for @qRepeatEachVerse.
  ///
  /// In ar, this message translates to:
  /// **'تكرار كل آية'**
  String get qRepeatEachVerse;

  /// No description provided for @qOnce.
  ///
  /// In ar, this message translates to:
  /// **'مرة'**
  String get qOnce;

  /// No description provided for @qRepeatThePassage.
  ///
  /// In ar, this message translates to:
  /// **'تكرار المقطع'**
  String get qRepeatThePassage;

  /// No description provided for @qNonStop.
  ///
  /// In ar, this message translates to:
  /// **'بلا توقف'**
  String get qNonStop;

  /// No description provided for @qRepeatThePassageNonStop.
  ///
  /// In ar, this message translates to:
  /// **'تكرار المقطع بلا توقف'**
  String get qRepeatThePassageNonStop;

  /// No description provided for @qSpeed.
  ///
  /// In ar, this message translates to:
  /// **'السرعة'**
  String get qSpeed;

  /// No description provided for @qChange.
  ///
  /// In ar, this message translates to:
  /// **'تغيير'**
  String get qChange;

  /// No description provided for @qSearchASurahByName.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن سورة بالاسم أو الرقم'**
  String get qSearchASurahByName;

  /// No description provided for @qDownloadRecitations.
  ///
  /// In ar, this message translates to:
  /// **'تحميل التلاوات'**
  String get qDownloadRecitations;

  /// No description provided for @qToListenOffline.
  ///
  /// In ar, this message translates to:
  /// **'للاستماع دون إنترنت'**
  String get qToListenOffline;

  /// No description provided for @qDownload.
  ///
  /// In ar, this message translates to:
  /// **'تحميل'**
  String get qDownload;

  /// No description provided for @qFromSurah.
  ///
  /// In ar, this message translates to:
  /// **'من سورة'**
  String get qFromSurah;

  /// No description provided for @qToSurah.
  ///
  /// In ar, this message translates to:
  /// **'إلى سورة'**
  String get qToSurah;

  /// No description provided for @qReciter.
  ///
  /// In ar, this message translates to:
  /// **'القارئ'**
  String get qReciter;

  /// No description provided for @qTheDownloadStoppedCheckYour.
  ///
  /// In ar, this message translates to:
  /// **'توقف التحميل، تحقّق من الاتصال ثم أعد المحاولة. ما حُمّل محفوظ.'**
  String get qTheDownloadStoppedCheckYour;

  /// No description provided for @qNoDownloadedRecitationsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تلاوات محمّلة بعد'**
  String get qNoDownloadedRecitationsYet;

  /// No description provided for @qDeleteAllDownloadedRecitations.
  ///
  /// In ar, this message translates to:
  /// **'حذف كل التلاوات المحمّلة؟'**
  String get qDeleteAllDownloadedRecitations;

  /// No description provided for @qYouWillNeedTheInternet.
  ///
  /// In ar, this message translates to:
  /// **'ستحتاج إلى الإنترنت للاستماع إليها مجددًا.'**
  String get qYouWillNeedTheInternet;

  /// No description provided for @qDeleteAll.
  ///
  /// In ar, this message translates to:
  /// **'حذف الكل'**
  String get qDeleteAll;

  /// No description provided for @qDeleteThisReciterSRecitations.
  ///
  /// In ar, this message translates to:
  /// **'حذف تلاوات هذا القارئ'**
  String get qDeleteThisReciterSRecitations;

  /// No description provided for @qChooseVerse.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الآية'**
  String get qChooseVerse;

  /// No description provided for @qPreviousVerse.
  ///
  /// In ar, this message translates to:
  /// **'الآية السابقة'**
  String get qPreviousVerse;

  /// No description provided for @qPause.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مؤقت'**
  String get qPause;

  /// No description provided for @qNextVerse.
  ///
  /// In ar, this message translates to:
  /// **'الآية التالية'**
  String get qNextVerse;

  /// No description provided for @qEnd.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء'**
  String get qEnd;

  /// No description provided for @qRecitationFinished.
  ///
  /// In ar, this message translates to:
  /// **'انتهت التلاوة'**
  String get qRecitationFinished;

  /// No description provided for @qOneVerse.
  ///
  /// In ar, this message translates to:
  /// **'آية واحدة'**
  String get qOneVerse;

  /// No description provided for @qGoToVerse2.
  ///
  /// In ar, this message translates to:
  /// **'الانتقال إلى آية'**
  String get qGoToVerse2;

  /// No description provided for @qFavourites.
  ///
  /// In ar, this message translates to:
  /// **'المفضّلون'**
  String get qFavourites;

  /// No description provided for @qAllReciters.
  ///
  /// In ar, this message translates to:
  /// **'كل القرّاء'**
  String get qAllReciters;

  /// No description provided for @qStopSample.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف العينة'**
  String get qStopSample;

  /// No description provided for @qListenToASample.
  ///
  /// In ar, this message translates to:
  /// **'استمع لعينة'**
  String get qListenToASample;

  /// No description provided for @qRemoveFromFavourites.
  ///
  /// In ar, this message translates to:
  /// **'إزالة من المفضّلين'**
  String get qRemoveFromFavourites;

  /// No description provided for @qAddToFavourites.
  ///
  /// In ar, this message translates to:
  /// **'إضافة إلى المفضّلين'**
  String get qAddToFavourites;

  /// No description provided for @qChooseTheSurah.
  ///
  /// In ar, this message translates to:
  /// **'اختر السورة'**
  String get qChooseTheSurah;

  /// No description provided for @qPassage.
  ///
  /// In ar, this message translates to:
  /// **'المقطع'**
  String get qPassage;

  /// No description provided for @qBack5Seconds.
  ///
  /// In ar, this message translates to:
  /// **'رجوع ٥ ثوانٍ'**
  String get qBack5Seconds;

  /// No description provided for @qForward5Seconds.
  ///
  /// In ar, this message translates to:
  /// **'تقديم ٥ ثوانٍ'**
  String get qForward5Seconds;

  /// No description provided for @qVersesCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ الآيات'**
  String get qVersesCopied;

  /// No description provided for @qVerseCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ الآية'**
  String get qVerseCopied;

  /// No description provided for @qNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get qNote;

  /// No description provided for @qTafsir.
  ///
  /// In ar, this message translates to:
  /// **'التفسير'**
  String get qTafsir;

  /// No description provided for @qVerses.
  ///
  /// In ar, this message translates to:
  /// **'الآيات'**
  String get qVerses;

  /// No description provided for @qVerse.
  ///
  /// In ar, this message translates to:
  /// **'الآية'**
  String get qVerse;

  /// No description provided for @qContinue.
  ///
  /// In ar, this message translates to:
  /// **'استمرار'**
  String get qContinue;

  /// No description provided for @qFromTo.
  ///
  /// In ar, this message translates to:
  /// **'من… إلى'**
  String get qFromTo;

  /// No description provided for @qTapAnyWordInThe.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على أي كلمة في الآية لترى معناها وتسمع نطقها'**
  String get qTapAnyWordInThe;

  /// No description provided for @qPreviousWord.
  ///
  /// In ar, this message translates to:
  /// **'الكلمة السابقة'**
  String get qPreviousWord;

  /// No description provided for @qNextWord.
  ///
  /// In ar, this message translates to:
  /// **'الكلمة التالية'**
  String get qNextWord;

  /// No description provided for @qEditTheMistakeMark.
  ///
  /// In ar, this message translates to:
  /// **'تعديل علامة الخطأ'**
  String get qEditTheMistakeMark;

  /// No description provided for @qMarkAMistakeInThis.
  ///
  /// In ar, this message translates to:
  /// **'علّم خطأً في هذه الكلمة'**
  String get qMarkAMistakeInThis;

  /// No description provided for @qListen2.
  ///
  /// In ar, this message translates to:
  /// **'استمع'**
  String get qListen2;

  /// No description provided for @qCouldNotShowThisInformation.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر عرض المعلومة'**
  String get qCouldNotShowThisInformation;

  /// No description provided for @commonResume.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get commonResume;

  /// No description provided for @qStopScrolling.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف التمرير'**
  String get qStopScrolling;

  /// No description provided for @qRecite.
  ///
  /// In ar, this message translates to:
  /// **'التسميع'**
  String get qRecite;

  /// No description provided for @qMushafView.
  ///
  /// In ar, this message translates to:
  /// **'عرض المصحف'**
  String get qMushafView;

  /// No description provided for @qVersesWithTafsir.
  ///
  /// In ar, this message translates to:
  /// **'الآيات مع التفسير'**
  String get qVersesWithTafsir;

  /// No description provided for @qAutoScroll.
  ///
  /// In ar, this message translates to:
  /// **'تمرير تلقائي'**
  String get qAutoScroll;

  /// No description provided for @qReadingSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات القراءة'**
  String get qReadingSettings;

  /// No description provided for @qRecitationMode.
  ///
  /// In ar, this message translates to:
  /// **'وضع التسميع'**
  String get qRecitationMode;

  /// No description provided for @qBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get qBack;

  /// No description provided for @qIndex.
  ///
  /// In ar, this message translates to:
  /// **'الفهرس'**
  String get qIndex;

  /// No description provided for @qSearch.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get qSearch;

  /// No description provided for @qBookmarks.
  ///
  /// In ar, this message translates to:
  /// **'العلامات'**
  String get qBookmarks;

  /// No description provided for @qYourCollectionsAndNotes.
  ///
  /// In ar, this message translates to:
  /// **'تصنيفاتك وملاحظاتك'**
  String get qYourCollectionsAndNotes;

  /// No description provided for @qNewCollection.
  ///
  /// In ar, this message translates to:
  /// **'تصنيف جديد'**
  String get qNewCollection;

  /// No description provided for @qKhatmas.
  ///
  /// In ar, this message translates to:
  /// **'الختمات'**
  String get qKhatmas;

  /// No description provided for @qStartAKhatma.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ ختمة'**
  String get qStartAKhatma;

  /// No description provided for @qNotes.
  ///
  /// In ar, this message translates to:
  /// **'الملاحظات'**
  String get qNotes;

  /// No description provided for @qNoNotes.
  ///
  /// In ar, this message translates to:
  /// **'لا ملاحظات'**
  String get qNoNotes;

  /// No description provided for @qMistakes.
  ///
  /// In ar, this message translates to:
  /// **'الأخطاء'**
  String get qMistakes;

  /// No description provided for @qNoMistakes.
  ///
  /// In ar, this message translates to:
  /// **'لا أخطاء'**
  String get qNoMistakes;

  /// No description provided for @qCollectYourVerses.
  ///
  /// In ar, this message translates to:
  /// **'صنّف آياتك'**
  String get qCollectYourVerses;

  /// No description provided for @qCreateACollection.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء تصنيف'**
  String get qCreateACollection;

  /// No description provided for @qToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get qToday;

  /// No description provided for @qYesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get qYesterday;

  /// No description provided for @qNoVerses.
  ///
  /// In ar, this message translates to:
  /// **'لا آيات'**
  String get qNoVerses;

  /// No description provided for @qTwoVerses.
  ///
  /// In ar, this message translates to:
  /// **'آيتان'**
  String get qTwoVerses;

  /// No description provided for @qManyVerses.
  ///
  /// In ar, this message translates to:
  /// **'آيات كثيرة'**
  String get qManyVerses;

  /// No description provided for @qOnePlace.
  ///
  /// In ar, this message translates to:
  /// **'موضع واحد'**
  String get qOnePlace;

  /// No description provided for @qAVerseWasRemoved.
  ///
  /// In ar, this message translates to:
  /// **'حُذفت آية'**
  String get qAVerseWasRemoved;

  /// No description provided for @qTheCollectionIsEmptyAnd.
  ///
  /// In ar, this message translates to:
  /// **'التصنيف فارغ، وسيُحذف.'**
  String get qTheCollectionIsEmptyAnd;

  /// No description provided for @qSingleOnePlace.
  ///
  /// In ar, this message translates to:
  /// **'فردي · موضع واحد'**
  String get qSingleOnePlace;

  /// No description provided for @qEditCollection.
  ///
  /// In ar, this message translates to:
  /// **'تعديل التصنيف'**
  String get qEditCollection;

  /// No description provided for @qDeleteCollection.
  ///
  /// In ar, this message translates to:
  /// **'حذف التصنيف'**
  String get qDeleteCollection;

  /// No description provided for @qClearAll.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الكل'**
  String get qClearAll;

  /// No description provided for @qSelectAll.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل'**
  String get qSelectAll;

  /// No description provided for @qDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get qDate;

  /// No description provided for @qMushafOrder.
  ///
  /// In ar, this message translates to:
  /// **'المصحف'**
  String get qMushafOrder;

  /// No description provided for @qSelect.
  ///
  /// In ar, this message translates to:
  /// **'تحديد'**
  String get qSelect;

  /// No description provided for @qASingleMarkItMoves.
  ///
  /// In ar, this message translates to:
  /// **'علامة فردية: تنتقل إلى أي آية تضيفها إليها، فتبقى دائماً حيث وصلت.'**
  String get qASingleMarkItMoves;

  /// No description provided for @qYouHaveNotPlacedThe.
  ///
  /// In ar, this message translates to:
  /// **'لم تضع العلامة بعد'**
  String get qYouHaveNotPlacedThe;

  /// No description provided for @qYouAreNowAt.
  ///
  /// In ar, this message translates to:
  /// **'أنت الآن في'**
  String get qYouAreNowAt;

  /// No description provided for @qYourPlaces.
  ///
  /// In ar, this message translates to:
  /// **'مواضعك'**
  String get qYourPlaces;

  /// No description provided for @qReflection.
  ///
  /// In ar, this message translates to:
  /// **'تدبر'**
  String get qReflection;

  /// No description provided for @collectionPresetMemorise.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get collectionPresetMemorise;

  /// No description provided for @qReview.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get qReview;

  /// No description provided for @qDuas.
  ///
  /// In ar, this message translates to:
  /// **'أدعية'**
  String get qDuas;

  /// No description provided for @qIReachedHere.
  ///
  /// In ar, this message translates to:
  /// **'وصلت هنا'**
  String get qIReachedHere;

  /// No description provided for @qTodaySPortion.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم'**
  String get qTodaySPortion;

  /// No description provided for @qKhatma2.
  ///
  /// In ar, this message translates to:
  /// **'الختمة'**
  String get qKhatma2;

  /// No description provided for @qWriteANameForThe.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسماً للتصنيف'**
  String get qWriteANameForThe;

  /// No description provided for @qYouAlreadyHaveACollection.
  ///
  /// In ar, this message translates to:
  /// **'لديك تصنيف بهذا الاسم'**
  String get qYouAlreadyHaveACollection;

  /// No description provided for @qCollectionName.
  ///
  /// In ar, this message translates to:
  /// **'اسم التصنيف'**
  String get qCollectionName;

  /// No description provided for @qType.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get qType;

  /// No description provided for @qColour.
  ///
  /// In ar, this message translates to:
  /// **'اللون'**
  String get qColour;

  /// No description provided for @qEGReflectionMemorising.
  ///
  /// In ar, this message translates to:
  /// **'مثل: تدبر، حفظ...'**
  String get qEGReflectionMemorising;

  /// No description provided for @qOk.
  ///
  /// In ar, this message translates to:
  /// **'موافق'**
  String get qOk;

  /// No description provided for @qNoNotesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا ملاحظات بعد'**
  String get qNoNotesYet;

  /// No description provided for @qLongPressAVerseThen.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطوّلاً على آية، ثم «ملاحظة» لتكتب تدبّرك أو فائدة تعود إليها.'**
  String get qLongPressAVerseThen;

  /// No description provided for @qNoteDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذفت الملاحظة'**
  String get qNoteDeleted;

  /// No description provided for @qEditNote.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الملاحظة'**
  String get qEditNote;

  /// No description provided for @qDiscardChanges.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل التعديلات؟'**
  String get qDiscardChanges;

  /// No description provided for @qTheNoteIsNotSaved.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحفظ الملاحظة بعد.'**
  String get qTheNoteIsNotSaved;

  /// No description provided for @qDiscard.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل'**
  String get qDiscard;

  /// No description provided for @qDeleteTheNote.
  ///
  /// In ar, this message translates to:
  /// **'حذف الملاحظة؟'**
  String get qDeleteTheNote;

  /// No description provided for @qDeleteNote.
  ///
  /// In ar, this message translates to:
  /// **'حذف الملاحظة'**
  String get qDeleteNote;

  /// No description provided for @qSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get qSave;

  /// No description provided for @qWriteYourReflectionOrA.
  ///
  /// In ar, this message translates to:
  /// **'اكتب تدبّرك أو فائدة عن هذه الآية...'**
  String get qWriteYourReflectionOrA;

  /// No description provided for @qUndo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get qUndo;

  /// No description provided for @qHide.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء'**
  String get qHide;

  /// No description provided for @qVerseNumberOrAWord.
  ///
  /// In ar, this message translates to:
  /// **'رقم الآية أو كلمة منها'**
  String get qVerseNumberOrAWord;

  /// No description provided for @qCouldNotLoadTheVerses.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الآيات'**
  String get qCouldNotLoadTheVerses;

  /// No description provided for @qNoVerseWithThisNumber.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد آية بهذا الرقم أو النص'**
  String get qNoVerseWithThisNumber;

  /// No description provided for @qSurahs.
  ///
  /// In ar, this message translates to:
  /// **'السور'**
  String get qSurahs;

  /// No description provided for @qJuz.
  ///
  /// In ar, this message translates to:
  /// **'الأجزاء'**
  String get qJuz;

  /// No description provided for @qHideQuarters.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء الأرباع'**
  String get qHideQuarters;

  /// No description provided for @qShowQuarters.
  ///
  /// In ar, this message translates to:
  /// **'عرض الأرباع'**
  String get qShowQuarters;

  /// No description provided for @qChooseAVerse.
  ///
  /// In ar, this message translates to:
  /// **'اختر آية'**
  String get qChooseAVerse;

  /// No description provided for @qCloseTheVerseList.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق قائمة الآيات'**
  String get qCloseTheVerseList;

  /// No description provided for @qClear.
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get qClear;

  /// No description provided for @qLoadingTheIndex.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحميل الفهرس…'**
  String get qLoadingTheIndex;

  /// No description provided for @qNoSurahWithThisName.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد سورة بهذا الاسم'**
  String get qNoSurahWithThisName;

  /// No description provided for @qTryPartOfTheName.
  ///
  /// In ar, this message translates to:
  /// **'جرّب جزءاً من الاسم مثل «بقرة» أو رقم السورة مثل ١٨'**
  String get qTryPartOfTheName;

  /// No description provided for @qMeccan.
  ///
  /// In ar, this message translates to:
  /// **'مكية'**
  String get qMeccan;

  /// No description provided for @qMedinan.
  ///
  /// In ar, this message translates to:
  /// **'مدنية'**
  String get qMedinan;

  /// No description provided for @qTodaySPortionDone.
  ///
  /// In ar, this message translates to:
  /// **'أتممت ورد اليوم'**
  String get qTodaySPortionDone;

  /// No description provided for @qContinueReading.
  ///
  /// In ar, this message translates to:
  /// **'تابع القراءة'**
  String get qContinueReading;

  /// No description provided for @qStartReading.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ القراءة'**
  String get qStartReading;

  /// No description provided for @qKhatmaName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الختمة'**
  String get qKhatmaName;

  /// No description provided for @qRename.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الاسم'**
  String get qRename;

  /// No description provided for @qProgress.
  ///
  /// In ar, this message translates to:
  /// **'التقدّم'**
  String get qProgress;

  /// No description provided for @qDaysInARow.
  ///
  /// In ar, this message translates to:
  /// **'أيام متتالية'**
  String get qDaysInARow;

  /// No description provided for @qDays.
  ///
  /// In ar, this message translates to:
  /// **'الأيام'**
  String get qDays;

  /// No description provided for @qIfYouMissADay.
  ///
  /// In ar, this message translates to:
  /// **'إذا فاتك يوم'**
  String get qIfYouMissADay;

  /// No description provided for @qContinuousKhatma.
  ///
  /// In ar, this message translates to:
  /// **'ختمة مستمرة'**
  String get qContinuousKhatma;

  /// No description provided for @qWhenItIsDoneA.
  ///
  /// In ar, this message translates to:
  /// **'عند إتمامها تبدأ ختمة جديدة بنفس الإعدادات تلقائيًا'**
  String get qWhenItIsDoneA;

  /// No description provided for @qNoReminder.
  ///
  /// In ar, this message translates to:
  /// **'بدون تذكير'**
  String get qNoReminder;

  /// No description provided for @qYourProgressInThisKhatma.
  ///
  /// In ar, this message translates to:
  /// **'يُحذف تقدّمك في هذه الختمة.'**
  String get qYourProgressInThisKhatma;

  /// No description provided for @qDeleteKhatma.
  ///
  /// In ar, this message translates to:
  /// **'حذف الختمة'**
  String get qDeleteKhatma;

  /// No description provided for @qComplete.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get qComplete;

  /// No description provided for @qPartial.
  ///
  /// In ar, this message translates to:
  /// **'جزئي'**
  String get qPartial;

  /// No description provided for @qMissed.
  ///
  /// In ar, this message translates to:
  /// **'فائت'**
  String get qMissed;

  /// No description provided for @khatmaDayToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get khatmaDayToday;

  /// No description provided for @qDuaForCompletingTheQuran.
  ///
  /// In ar, this message translates to:
  /// **'دعاء ختم القران'**
  String get qDuaForCompletingTheQuran;

  /// No description provided for @qDuaForCompletingTheQuran2.
  ///
  /// In ar, this message translates to:
  /// **'دعاء ختم القرآن'**
  String get qDuaForCompletingTheQuran2;

  /// No description provided for @qStartANewKhatma.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ ختمة جديدة'**
  String get qStartANewKhatma;

  /// No description provided for @qLessThanHalfAJuz.
  ///
  /// In ar, this message translates to:
  /// **'أقل من نصف جزء يوميًا'**
  String get qLessThanHalfAJuz;

  /// No description provided for @qAboutHalfAJuzA.
  ///
  /// In ar, this message translates to:
  /// **'حوالي نصف جزء يوميًا'**
  String get qAboutHalfAJuzA;

  /// No description provided for @qAboutOneJuzADay.
  ///
  /// In ar, this message translates to:
  /// **'حوالي جزء يوميًا'**
  String get qAboutOneJuzADay;

  /// No description provided for @qAboutOneAndAHalf.
  ///
  /// In ar, this message translates to:
  /// **'حوالي جزء ونصف يوميًا'**
  String get qAboutOneAndAHalf;

  /// No description provided for @qCompleteTheQuranWithA.
  ///
  /// In ar, this message translates to:
  /// **'اختم القرآن بخطة تناسبك'**
  String get qCompleteTheQuranWithA;

  /// No description provided for @qNewKhatma.
  ///
  /// In ar, this message translates to:
  /// **'ختمة جديدة'**
  String get qNewKhatma;

  /// No description provided for @qKhatmasYouCompleted.
  ///
  /// In ar, this message translates to:
  /// **'ختمات أتممتها'**
  String get qKhatmasYouCompleted;

  /// No description provided for @qStartTheKhatma.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الختمة'**
  String get qStartTheKhatma;

  /// No description provided for @qKhatmaNameEGRamadan.
  ///
  /// In ar, this message translates to:
  /// **'اسم الختمة (مثل: ختمة رمضان)'**
  String get qKhatmaNameEGRamadan;

  /// No description provided for @qDuration.
  ///
  /// In ar, this message translates to:
  /// **'المدة'**
  String get qDuration;

  /// No description provided for @qOtherDuration.
  ///
  /// In ar, this message translates to:
  /// **'مدة أخرى'**
  String get qOtherDuration;

  /// No description provided for @qNumberOfDays.
  ///
  /// In ar, this message translates to:
  /// **'عدد الأيام'**
  String get qNumberOfDays;

  /// No description provided for @qStart.
  ///
  /// In ar, this message translates to:
  /// **'البداية'**
  String get qStart;

  /// No description provided for @qFromAlFatiha.
  ///
  /// In ar, this message translates to:
  /// **'من الفاتحة'**
  String get qFromAlFatiha;

  /// No description provided for @qPortionSplit.
  ///
  /// In ar, this message translates to:
  /// **'تقسيم الورد'**
  String get qPortionSplit;

  /// No description provided for @qTafsirUnderTheVerses.
  ///
  /// In ar, this message translates to:
  /// **'التفسير تحت الآيات'**
  String get qTafsirUnderTheVerses;

  /// No description provided for @qNoTafsir.
  ///
  /// In ar, this message translates to:
  /// **'بدون تفسير'**
  String get qNoTafsir;

  /// No description provided for @qOtherTafsirsFromTheLibrary.
  ///
  /// In ar, this message translates to:
  /// **'تفاسير أخرى من المكتبة'**
  String get qOtherTafsirsFromTheLibrary;

  /// No description provided for @qNote2.
  ///
  /// In ar, this message translates to:
  /// **'الملاحظة'**
  String get qNote2;

  /// No description provided for @qListenFromThisVerse.
  ///
  /// In ar, this message translates to:
  /// **'استماع من هذه الآية'**
  String get qListenFromThisVerse;

  /// No description provided for @qVerseOptions.
  ///
  /// In ar, this message translates to:
  /// **'خيارات الآية'**
  String get qVerseOptions;

  /// No description provided for @qShowLess.
  ///
  /// In ar, this message translates to:
  /// **'عرض أقل'**
  String get qShowLess;

  /// No description provided for @qMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get qMore;

  /// No description provided for @qNoMarkedMistakes.
  ///
  /// In ar, this message translates to:
  /// **'لا أخطاء معلّمة'**
  String get qNoMarkedMistakes;

  /// No description provided for @qLongPressAVerseThen2.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطوّلاً على آية، ثم القلم بجانب الكلمة لتعلّم خطأً فيها.'**
  String get qLongPressAVerseThen2;

  /// No description provided for @qShowThemOnThePages.
  ///
  /// In ar, this message translates to:
  /// **'إظهارها في الصفحات'**
  String get qShowThemOnThePages;

  /// No description provided for @qTheVerseSMarksWere.
  ///
  /// In ar, this message translates to:
  /// **'مُسحت علامات الآية'**
  String get qTheVerseSMarksWere;

  /// No description provided for @qMistakeMark.
  ///
  /// In ar, this message translates to:
  /// **'علامة خطأ'**
  String get qMistakeMark;

  /// No description provided for @qEditTheMark.
  ///
  /// In ar, this message translates to:
  /// **'تعديل العلامة'**
  String get qEditTheMark;

  /// No description provided for @qPlaceTheMark.
  ///
  /// In ar, this message translates to:
  /// **'ضع العلامة'**
  String get qPlaceTheMark;

  /// No description provided for @qClearIt.
  ///
  /// In ar, this message translates to:
  /// **'امسحها'**
  String get qClearIt;

  /// No description provided for @qMistakeType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الخطأ'**
  String get qMistakeType;

  /// No description provided for @qTimes.
  ///
  /// In ar, this message translates to:
  /// **'عدد المرات'**
  String get qTimes;

  /// No description provided for @qNoteOptional.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختياري)'**
  String get qNoteOptional;

  /// No description provided for @qTheLastReadMarkWas.
  ///
  /// In ar, this message translates to:
  /// **'أُزيلت علامة آخر قراءة'**
  String get qTheLastReadMarkWas;

  /// No description provided for @qTheLastReadMarkWas2.
  ///
  /// In ar, this message translates to:
  /// **'وُضعت علامة آخر قراءة على هذه الصفحة'**
  String get qTheLastReadMarkWas2;

  /// No description provided for @qRemoveTheLastReadMark.
  ///
  /// In ar, this message translates to:
  /// **'إزالة علامة آخر قراءة'**
  String get qRemoveTheLastReadMark;

  /// No description provided for @qPlaceTheLastReadMark.
  ///
  /// In ar, this message translates to:
  /// **'وضع علامة آخر قراءة'**
  String get qPlaceTheLastReadMark;

  /// No description provided for @qSurahInformation.
  ///
  /// In ar, this message translates to:
  /// **'معلومات السورة'**
  String get qSurahInformation;

  /// No description provided for @qFromVerse.
  ///
  /// In ar, this message translates to:
  /// **'من آية'**
  String get qFromVerse;

  /// No description provided for @qToVerse.
  ///
  /// In ar, this message translates to:
  /// **'إلى آية'**
  String get qToVerse;

  /// No description provided for @qPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة'**
  String get qPage;

  /// No description provided for @qSurah.
  ///
  /// In ar, this message translates to:
  /// **'السورة'**
  String get qSurah;

  /// No description provided for @qFrom.
  ///
  /// In ar, this message translates to:
  /// **'من'**
  String get qFrom;

  /// No description provided for @qTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى'**
  String get qTo;

  /// No description provided for @qRecentSearches.
  ///
  /// In ar, this message translates to:
  /// **'عمليات البحث الأخيرة'**
  String get qRecentSearches;

  /// No description provided for @qSearchForAVerseOr.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن آية أو سورة'**
  String get qSearchForAVerseOr;

  /// No description provided for @qSearchTheHolyQuran.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في القرآن الكريم'**
  String get qSearchTheHolyQuran;

  /// No description provided for @qKeepTyping.
  ///
  /// In ar, this message translates to:
  /// **'أكمل الكتابة'**
  String get qKeepTyping;

  /// No description provided for @qTypeAtLeastTwoLetters.
  ///
  /// In ar, this message translates to:
  /// **'اكتب حرفين على الأقل للبحث في الآيات.'**
  String get qTypeAtLeastTwoLetters;

  /// No description provided for @qCheckTheWordOrTry.
  ///
  /// In ar, this message translates to:
  /// **'تأكد من الكلمة، أو جرّب جزءاً منها.'**
  String get qCheckTheWordOrTry;

  /// No description provided for @qTurnOffExactMatch.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف البحث المطابق'**
  String get qTurnOffExactMatch;

  /// No description provided for @qOccurrences.
  ///
  /// In ar, this message translates to:
  /// **'تكرار الكلمة'**
  String get qOccurrences;

  /// No description provided for @qExactMatch.
  ///
  /// In ar, this message translates to:
  /// **'بحث مطابق'**
  String get qExactMatch;

  /// No description provided for @qAppearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get qAppearance;

  /// No description provided for @qReading.
  ///
  /// In ar, this message translates to:
  /// **'القراءة'**
  String get qReading;

  /// No description provided for @qTajweedColours.
  ///
  /// In ar, this message translates to:
  /// **'تلوين التجويد'**
  String get qTajweedColours;

  /// No description provided for @qColourTheLettersByThe.
  ///
  /// In ar, this message translates to:
  /// **'تلوين الحروف حسب أحكام التجويد'**
  String get qColourTheLettersByThe;

  /// No description provided for @qTajweedColoursGuide.
  ///
  /// In ar, this message translates to:
  /// **'ألوان التجويد'**
  String get qTajweedColoursGuide;

  /// No description provided for @qLearnWhatEachColourMeans.
  ///
  /// In ar, this message translates to:
  /// **'تعرّف على معنى كل لون'**
  String get qLearnWhatEachColourMeans;

  /// No description provided for @qPageTurning.
  ///
  /// In ar, this message translates to:
  /// **'تقليب الصفحات'**
  String get qPageTurning;

  /// No description provided for @qKeepTheScreenOn.
  ///
  /// In ar, this message translates to:
  /// **'إبقاء الشاشة مضاءة'**
  String get qKeepTheScreenOn;

  /// No description provided for @qTheScreenStaysOnWhile.
  ///
  /// In ar, this message translates to:
  /// **'لا تنطفئ الشاشة أثناء القراءة'**
  String get qTheScreenStaysOnWhile;

  /// No description provided for @qRecitations.
  ///
  /// In ar, this message translates to:
  /// **'التلاوات'**
  String get qRecitations;

  /// No description provided for @qRestoreTheDefaultSettings.
  ///
  /// In ar, this message translates to:
  /// **'استعادة الإعدادات الافتراضية؟'**
  String get qRestoreTheDefaultSettings;

  /// No description provided for @qRestore.
  ///
  /// In ar, this message translates to:
  /// **'استعادة'**
  String get qRestore;

  /// No description provided for @qRestoreDefaultSettings.
  ///
  /// In ar, this message translates to:
  /// **'استعادة الإعدادات الافتراضية'**
  String get qRestoreDefaultSettings;

  /// No description provided for @qChooseAColourToSee.
  ///
  /// In ar, this message translates to:
  /// **'اختر لونًا لترى مثاله من المصحف'**
  String get qChooseAColourToSee;

  /// No description provided for @qTheColoursHelpWithReading.
  ///
  /// In ar, this message translates to:
  /// **'الألوان تُعين على القراءة، وإتقان الأحكام بالتلقّي على معلّم.'**
  String get qTheColoursHelpWithReading;

  /// No description provided for @shareContinued.
  ///
  /// In ar, this message translates to:
  /// **'تابع'**
  String get shareContinued;

  /// No description provided for @qCouldNotCreateTheImage.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إنشاء الصورة'**
  String get qCouldNotCreateTheImage;

  /// No description provided for @qNone.
  ///
  /// In ar, this message translates to:
  /// **'بدون'**
  String get qNone;

  /// No description provided for @qInTheOrderYouChoose.
  ///
  /// In ar, this message translates to:
  /// **'بالترتيب الذي تختاره'**
  String get qInTheOrderYouChoose;

  /// No description provided for @qDownloadATafsirFromThe.
  ///
  /// In ar, this message translates to:
  /// **'حمّل تفسيراً من مكتبة التفاسير ليظهر هنا'**
  String get qDownloadATafsirFromThe;

  /// No description provided for @qOptions.
  ///
  /// In ar, this message translates to:
  /// **'الخيارات'**
  String get qOptions;

  /// No description provided for @qAppSignature.
  ///
  /// In ar, this message translates to:
  /// **'توقيع التطبيق'**
  String get qAppSignature;

  /// No description provided for @qImage.
  ///
  /// In ar, this message translates to:
  /// **'صورة'**
  String get qImage;

  /// No description provided for @qText.
  ///
  /// In ar, this message translates to:
  /// **'نص'**
  String get qText;

  /// No description provided for @qRevelation.
  ///
  /// In ar, this message translates to:
  /// **'نزولها'**
  String get qRevelation;

  /// No description provided for @qVerses2.
  ///
  /// In ar, this message translates to:
  /// **'آياتها'**
  String get qVerses2;

  /// No description provided for @qOrder.
  ///
  /// In ar, this message translates to:
  /// **'ترتيبها'**
  String get qOrder;

  /// No description provided for @qJuz2.
  ///
  /// In ar, this message translates to:
  /// **'الجزء'**
  String get qJuz2;

  /// No description provided for @qRead.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ'**
  String get qRead;

  /// No description provided for @qAboutTheSurah.
  ///
  /// In ar, this message translates to:
  /// **'عن السورة'**
  String get qAboutTheSurah;

  /// No description provided for @qTafsirLibrary.
  ///
  /// In ar, this message translates to:
  /// **'مكتبة التفاسير'**
  String get qTafsirLibrary;

  /// No description provided for @qTafsirCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ التفسير'**
  String get qTafsirCopied;

  /// No description provided for @qCouldNotReadThisTafsir.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر قراءة هذا التفسير'**
  String get qCouldNotReadThisTafsir;

  /// No description provided for @qNoUnusualWordsThatNeed.
  ///
  /// In ar, this message translates to:
  /// **'لا كلمات غريبة تحتاج بياناً في هذه الآية'**
  String get qNoUnusualWordsThatNeed;

  /// No description provided for @qAlWahidiMentionsNoReason.
  ///
  /// In ar, this message translates to:
  /// **'لا يذكر الواحدي سبب نزول لهذه الآية'**
  String get qAlWahidiMentionsNoReason;

  /// No description provided for @qThisBookHasNoTafsir.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد تفسير لهذه الآية في هذا الكتاب'**
  String get qThisBookHasNoTafsir;

  /// No description provided for @qHideTheChains.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء الأسانيد'**
  String get qHideTheChains;

  /// No description provided for @qShowTheChains.
  ///
  /// In ar, this message translates to:
  /// **'إظهار الأسانيد'**
  String get qShowTheChains;

  /// No description provided for @qAlWahidiSNarrationsWith.
  ///
  /// In ar, this message translates to:
  /// **'روايات الواحدي بأسانيدها، وفيها الصحيح وغيره.'**
  String get qAlWahidiSNarrationsWith;

  /// No description provided for @qQuranText.
  ///
  /// In ar, this message translates to:
  /// **'نص القرآن'**
  String get qQuranText;

  /// No description provided for @qTafsirText.
  ///
  /// In ar, this message translates to:
  /// **'نص التفسير'**
  String get qTafsirText;

  /// No description provided for @qShownBooksAppearUnderEach.
  ///
  /// In ar, this message translates to:
  /// **'المعروضة تظهر تحت كل آية بهذا الترتيب، اسحب من المقبض لتغييره'**
  String get qShownBooksAppearUnderEach;

  /// No description provided for @qHidden.
  ///
  /// In ar, this message translates to:
  /// **'مخفية'**
  String get qHidden;

  /// No description provided for @qAllTafsirsAreDownloadedOn.
  ///
  /// In ar, this message translates to:
  /// **'كل التفاسير محمّلة على جهازك'**
  String get qAllTafsirsAreDownloadedOn;

  /// No description provided for @qDownloadFailedCheckYourConnection.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحميل، تحقّق من الاتصال'**
  String get qDownloadFailedCheckYourConnection;

  /// No description provided for @qShow.
  ///
  /// In ar, this message translates to:
  /// **'إظهار'**
  String get qShow;

  /// No description provided for @qListenToTheVerse.
  ///
  /// In ar, this message translates to:
  /// **'استمع إلى الآية'**
  String get qListenToTheVerse;

  /// No description provided for @qBackToTheMushaf.
  ///
  /// In ar, this message translates to:
  /// **'رجوع إلى المصحف'**
  String get qBackToTheMushaf;

  /// No description provided for @qAccuracy.
  ///
  /// In ar, this message translates to:
  /// **'الدقة'**
  String get qAccuracy;

  /// No description provided for @qHideWords.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء الكلمات'**
  String get qHideWords;

  /// No description provided for @qShowWords.
  ///
  /// In ar, this message translates to:
  /// **'إظهار الكلمات'**
  String get qShowWords;

  /// No description provided for @qStartOver.
  ///
  /// In ar, this message translates to:
  /// **'إعادة من البداية'**
  String get qStartOver;

  /// No description provided for @qRecitationSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات التسميع'**
  String get qRecitationSettings;

  /// No description provided for @qDownloadTheRecitationModelTo.
  ///
  /// In ar, this message translates to:
  /// **'نزّل نموذج التسميع للبدء'**
  String get qDownloadTheRecitationModelTo;

  /// No description provided for @qPreparingTheMicrophone.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تجهيز الميكروفون…'**
  String get qPreparingTheMicrophone;

  /// No description provided for @qChecking.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التقييم…'**
  String get qChecking;

  /// No description provided for @qYouFinishedThePageMay.
  ///
  /// In ar, this message translates to:
  /// **'أتممت الصفحة، بارك الله فيك'**
  String get qYouFinishedThePageMay;

  /// No description provided for @qTapSoTheReciterReads.
  ///
  /// In ar, this message translates to:
  /// **'اضغط ليتلو القارئ ثم أعد بعده'**
  String get qTapSoTheReciterReads;

  /// No description provided for @qTapToStartThenRecite.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للبدء ثم اقرأ من حفظك'**
  String get qTapToStartThenRecite;

  /// No description provided for @qPreparingTheEngine.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تجهيز المحرّك…'**
  String get qPreparingTheEngine;

  /// No description provided for @qRecordingTapToStopWhen.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التسجيل، اضغط للإيقاف عند الانتهاء'**
  String get qRecordingTapToStopWhen;

  /// No description provided for @qStartRecitingFromAnyVerse.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التلاوة من أي آية في الصفحة'**
  String get qStartRecitingFromAnyVerse;

  /// No description provided for @qListening.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الاستماع…'**
  String get qListening;

  /// No description provided for @qCorrectTheWordThenContinue.
  ///
  /// In ar, this message translates to:
  /// **'صحّح الكلمة ثم تابع'**
  String get qCorrectTheWordThenContinue;

  /// No description provided for @qPaused.
  ///
  /// In ar, this message translates to:
  /// **'متوقف مؤقتًا'**
  String get qPaused;

  /// No description provided for @qTheRecitationWasNotRecognised.
  ///
  /// In ar, this message translates to:
  /// **'لم تُميَّز التلاوة · اضغط للتفاصيل'**
  String get qTheRecitationWasNotRecognised;

  /// No description provided for @qRecitationComplete.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل التسميع'**
  String get qRecitationComplete;

  /// No description provided for @qSomethingIsMissingInThe.
  ///
  /// In ar, this message translates to:
  /// **'نقصٌ في الكلمة'**
  String get qSomethingIsMissingInThe;

  /// No description provided for @qSomethingExtraInTheWord.
  ///
  /// In ar, this message translates to:
  /// **'زيادة في الكلمة'**
  String get qSomethingExtraInTheWord;

  /// No description provided for @qListening2.
  ///
  /// In ar, this message translates to:
  /// **'أستمع…'**
  String get qListening2;

  /// No description provided for @qRepeatTheWord.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الكلمة'**
  String get qRepeatTheWord;

  /// No description provided for @qAccept.
  ///
  /// In ar, this message translates to:
  /// **'قبول'**
  String get qAccept;

  /// No description provided for @qSkip.
  ///
  /// In ar, this message translates to:
  /// **'تخطٍّ'**
  String get qSkip;

  /// No description provided for @qTapRepeatTheWordThen.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «إعادة الكلمة» ثم انطقها صحيحة'**
  String get qTapRepeatTheWordThen;

  /// No description provided for @qSayTheWordNow.
  ///
  /// In ar, this message translates to:
  /// **'انطق الكلمة الآن…'**
  String get qSayTheWordNow;

  /// No description provided for @qWellDoneSaidCorrectly.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت، نطقٌ صحيح'**
  String get qWellDoneSaidCorrectly;

  /// No description provided for @qStillNotRightTryAgain.
  ///
  /// In ar, this message translates to:
  /// **'ما زال فيها خطأ، حاول مرة أخرى'**
  String get qStillNotRightTryAgain;

  /// No description provided for @qDownloadingTheModel.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تنزيل النموذج…'**
  String get qDownloadingTheModel;

  /// No description provided for @qYouCanCloseThisThe.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك إغلاق هذه النافذة، يستمر التنزيل'**
  String get qYouCanCloseThisThe;

  /// No description provided for @qTheModelIsReady.
  ///
  /// In ar, this message translates to:
  /// **'النموذج جاهز'**
  String get qTheModelIsReady;

  /// No description provided for @qDeleteTheRecitationModel.
  ///
  /// In ar, this message translates to:
  /// **'حذف نموذج التسميع؟'**
  String get qDeleteTheRecitationModel;

  /// No description provided for @qDownloadTheModel.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل النموذج'**
  String get qDownloadTheModel;

  /// No description provided for @qRecitationMode2.
  ///
  /// In ar, this message translates to:
  /// **'نمط التسميع'**
  String get qRecitationMode2;

  /// No description provided for @qTheRecitationStartsOverWhen.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ التسميع من جديد عند التغيير'**
  String get qTheRecitationStartsOverWhen;

  /// No description provided for @qStartReciting.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التسميع'**
  String get qStartReciting;

  /// No description provided for @qPleaseWait.
  ///
  /// In ar, this message translates to:
  /// **'انتظر قليلًا'**
  String get qPleaseWait;

  /// No description provided for @qDownloadTheRecitationModel.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل نموذج التسميع'**
  String get qDownloadTheRecitationModel;

  /// No description provided for @qDownloading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التنزيل'**
  String get qDownloading;

  /// No description provided for @qRecitationResult.
  ///
  /// In ar, this message translates to:
  /// **'نتيجة التسميع'**
  String get qRecitationResult;

  /// No description provided for @tasmeeAgain.
  ///
  /// In ar, this message translates to:
  /// **'إعادة'**
  String get tasmeeAgain;

  /// No description provided for @qNextPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة التالية'**
  String get qNextPage;

  /// No description provided for @qMistakes2.
  ///
  /// In ar, this message translates to:
  /// **'مواضع الخطأ'**
  String get qMistakes2;

  /// No description provided for @qAutomaticCorrectionCanBeWrong.
  ///
  /// In ar, this message translates to:
  /// **'التصحيح الآلي قد يخطئ ولا يغني عن معلّم مُجاز.'**
  String get qAutomaticCorrectionCanBeWrong;

  /// No description provided for @qMashaAllahPerfectlyMemorised.
  ///
  /// In ar, this message translates to:
  /// **'ما شاء الله، حفظٌ متقن'**
  String get qMashaAllahPerfectlyMemorised;

  /// No description provided for @qWellDoneAFewMistakes.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت، أخطاء قليلة'**
  String get qWellDoneAFewMistakes;

  /// No description provided for @qGoodReviewTheMarkedPlaces.
  ///
  /// In ar, this message translates to:
  /// **'جيد، راجع المواضع المعلَّمة'**
  String get qGoodReviewTheMarkedPlaces;

  /// No description provided for @qThePageNeedsReview.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج الصفحة إلى مراجعة'**
  String get qThePageNeedsReview;

  /// No description provided for @qCorrectWords.
  ///
  /// In ar, this message translates to:
  /// **'كلمات صحيحة'**
  String get qCorrectWords;

  /// No description provided for @qWordsWithMistakes.
  ///
  /// In ar, this message translates to:
  /// **'كلمات فيها خطأ'**
  String get qWordsWithMistakes;

  /// No description provided for @qWellDoneNoMistakesIn.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت! لا أخطاء في هذه التلاوة'**
  String get qWellDoneNoMistakesIn;

  /// No description provided for @qWeCouldNotCheckThe.
  ///
  /// In ar, this message translates to:
  /// **'لم نتمكّن من تقييم التلاوة'**
  String get qWeCouldNotCheckThe;

  /// No description provided for @qInThisModeWordsDo.
  ///
  /// In ar, this message translates to:
  /// **'لا تظهر الكلمات أثناء التلاوة في هذا الوضع، وتظهر النتيجة بعد الإيقاف.'**
  String get qInThisModeWordsDo;

  /// No description provided for @qServerAddress.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الخادم'**
  String get qServerAddress;

  /// No description provided for @qTestConnection.
  ///
  /// In ar, this message translates to:
  /// **'فحص الاتصال'**
  String get qTestConnection;

  /// No description provided for @qConnectedToTheServer.
  ///
  /// In ar, this message translates to:
  /// **'تم الاتصال بالخادم'**
  String get qConnectedToTheServer;

  /// No description provided for @qCouldNotConnectCheckThe.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال، تحقّق من العنوان'**
  String get qCouldNotConnectCheckThe;

  /// No description provided for @qMode.
  ///
  /// In ar, this message translates to:
  /// **'النمط'**
  String get qMode;

  /// No description provided for @qShowAllThePageS.
  ///
  /// In ar, this message translates to:
  /// **'عرض كلمات الصفحة كلها للمراجعة قبل التسميع'**
  String get qShowAllThePageS;

  /// No description provided for @qWordsAreAlwaysShownIn.
  ///
  /// In ar, this message translates to:
  /// **'الكلمات ظاهرة دائمًا في هذا النمط'**
  String get qWordsAreAlwaysShownIn;

  /// No description provided for @qEngine.
  ///
  /// In ar, this message translates to:
  /// **'المحرّك'**
  String get qEngine;

  /// No description provided for @qOnThePhone.
  ///
  /// In ar, this message translates to:
  /// **'على الجهاز'**
  String get qOnThePhone;

  /// No description provided for @qWorksOfflineAndMarksWords.
  ///
  /// In ar, this message translates to:
  /// **'يعمل دون إنترنت ويعلّم الكلمات مع التلاوة'**
  String get qWorksOfflineAndMarksWords;

  /// No description provided for @qServer.
  ///
  /// In ar, this message translates to:
  /// **'خادم'**
  String get qServer;

  /// No description provided for @qChecksTheRecitationAfterYou.
  ///
  /// In ar, this message translates to:
  /// **'يقيّم التلاوة بعد الإيقاف، ويحتاج عنوان خادم'**
  String get qChecksTheRecitationAfterYou;

  /// No description provided for @qAutomaticCorrectionCanBeWrong2.
  ///
  /// In ar, this message translates to:
  /// **'التصحيح الآلي قد يخطئ ولا يغني عن معلّم مُجاز، ودقّته أقل مع الأطفال دون 12 عامًا.'**
  String get qAutomaticCorrectionCanBeWrong2;

  /// No description provided for @pageFlowVertical.
  ///
  /// In ar, this message translates to:
  /// **'عمودي'**
  String get pageFlowVertical;

  /// No description provided for @surahTitle.
  ///
  /// In ar, this message translates to:
  /// **'سورة {name}'**
  String surahTitle(Object name);

  /// No description provided for @surahAyah.
  ///
  /// In ar, this message translates to:
  /// **'سورة {surah} · آية {ayah}'**
  String surahAyah(Object surah, Object ayah);

  /// No description provided for @tafsirSpan.
  ///
  /// In ar, this message translates to:
  /// **'تفسير الآيات {from}–{to} معًا'**
  String tafsirSpan(Object from, Object to);

  /// No description provided for @wirdDoneFrom.
  ///
  /// In ar, this message translates to:
  /// **'أتممت ورد اليوم من «{name}»'**
  String wirdDoneFrom(Object name);

  /// No description provided for @verseJuzPage.
  ///
  /// In ar, this message translates to:
  /// **'الآية {ayah} · {juz} · صفحة {page}'**
  String verseJuzPage(Object ayah, Object juz, Object page);

  /// No description provided for @timesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مرة} =2{مرتان} few{{count} مرات} other{{count} مرة}}'**
  String timesCount(int count);

  /// No description provided for @ayahCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا آيات} =1{آية واحدة} =2{آيتان} few{{count} آيات} other{{count} آية}}'**
  String ayahCount(int count);

  /// No description provided for @pagesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{صفحة واحدة} =2{صفحتان} few{{count} صفحات} other{{count} صفحة}}'**
  String pagesCount(int count);

  /// No description provided for @daysCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{يوم واحد} =2{يومان} few{{count} أيام} other{{count} يومًا}}'**
  String daysCount(int count);

  /// No description provided for @surahsDownloaded.
  ///
  /// In ar, this message translates to:
  /// **'{count} سورة محمّلة'**
  String surahsDownloaded(int count);

  /// No description provided for @downloadedTab.
  ///
  /// In ar, this message translates to:
  /// **'المحمّلة ({count})'**
  String downloadedTab(Object count);

  /// No description provided for @downloadVersesHint.
  ///
  /// In ar, this message translates to:
  /// **'{count} آية · تُحفظ على جهازك وتعمل دون إنترنت'**
  String downloadVersesHint(Object count);

  /// No description provided for @downloadingSurah.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحميل سورة {name}'**
  String downloadingSurah(Object name);

  /// No description provided for @downloadContinues.
  ///
  /// In ar, this message translates to:
  /// **'{reciter} · يستمر التحميل وأنت تقرأ'**
  String downloadContinues(Object reciter);

  /// No description provided for @allCount.
  ///
  /// In ar, this message translates to:
  /// **'الكل ({count})'**
  String allCount(Object count);

  /// No description provided for @deleteReciterDownloads.
  ///
  /// In ar, this message translates to:
  /// **'حذف كل تلاوات {reciter} المحمّلة؟'**
  String deleteReciterDownloads(Object reciter);

  /// No description provided for @numberedSurah.
  ///
  /// In ar, this message translates to:
  /// **'{number}. سورة {name}'**
  String numberedSurah(Object number, Object name);

  /// No description provided for @deleteSurahQ.
  ///
  /// In ar, this message translates to:
  /// **'حذف سورة {name}؟'**
  String deleteSurahQ(Object name);

  /// No description provided for @byReciter.
  ///
  /// In ar, this message translates to:
  /// **'بصوت {reciter}.'**
  String byReciter(Object reciter);

  /// No description provided for @downloadingPercent.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل · {percent}%'**
  String downloadingPercent(Object percent);

  /// No description provided for @fromTo.
  ///
  /// In ar, this message translates to:
  /// **'من {from} إلى {to}'**
  String fromTo(Object from, Object to);

  /// No description provided for @rangeTitle.
  ///
  /// In ar, this message translates to:
  /// **'{surah} · من آية {from} إلى {to}'**
  String rangeTitle(Object surah, Object from, Object to);

  /// No description provided for @surahVerse.
  ///
  /// In ar, this message translates to:
  /// **'{surah} · آية {ayah}'**
  String surahVerse(Object surah, Object ayah);

  /// No description provided for @wordNumber.
  ///
  /// In ar, this message translates to:
  /// **'الكلمة {n}'**
  String wordNumber(Object n);

  /// No description provided for @wordOf.
  ///
  /// In ar, this message translates to:
  /// **'الكلمة {n} من {total}'**
  String wordOf(Object n, Object total);

  /// No description provided for @wordInfoNeedsDownload.
  ///
  /// In ar, this message translates to:
  /// **'{kind} يحتاج تحميلاً واحداً، ثم يعمل دون إنترنت.'**
  String wordInfoNeedsDownload(Object kind);

  /// No description provided for @wordInfoNone.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد معلومة لهذه الكلمة في {kind}'**
  String wordInfoNone(Object kind);

  /// No description provided for @surahPageJuz.
  ///
  /// In ar, this message translates to:
  /// **'{surah} · صفحة {page} · الجزء {juz}'**
  String surahPageJuz(Object surah, Object page, Object juz);

  /// No description provided for @surahJuz.
  ///
  /// In ar, this message translates to:
  /// **'سورة {surah} · الجزء {juz}'**
  String surahJuz(Object surah, Object juz);

  /// No description provided for @pageJuz.
  ///
  /// In ar, this message translates to:
  /// **'صفحة {page} · الجزء {juz}'**
  String pageJuz(Object page, Object juz);

  /// No description provided for @pageNumber.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة {page}'**
  String pageNumber(Object page);

  /// No description provided for @pageShort.
  ///
  /// In ar, this message translates to:
  /// **'ص {page}'**
  String pageShort(Object page);

  /// No description provided for @collectionsEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'اجمع آيات للتدبر أو الحفظ، أو ضع علامة «وصلت هنا» تنتقل معك. كل تصنيف يلوّن آياته في الصفحة.'**
  String get collectionsEmptyHint;

  /// No description provided for @removedVerses.
  ///
  /// In ar, this message translates to:
  /// **'حُذفت {count}'**
  String removedVerses(Object count);

  /// No description provided for @fromCollection.
  ///
  /// In ar, this message translates to:
  /// **'{what} من «{name}»'**
  String fromCollection(Object what, Object name);

  /// No description provided for @deleteNamedQ.
  ///
  /// In ar, this message translates to:
  /// **'حذف «{name}»؟'**
  String deleteNamedQ(Object name);

  /// No description provided for @collectionDeleteMessage.
  ///
  /// In ar, this message translates to:
  /// **'يضم التصنيف {count}، وستُحذف معه وتزول ألوانها من الصفحات.'**
  String collectionDeleteMessage(Object count);

  /// No description provided for @collectionDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذف التصنيف «{name}»'**
  String collectionDeleted(Object name);

  /// No description provided for @multipleWithCount.
  ///
  /// In ar, this message translates to:
  /// **'متعدد · {count}'**
  String multipleWithCount(Object count);

  /// No description provided for @deleteCount.
  ///
  /// In ar, this message translates to:
  /// **'حذف ({count})'**
  String deleteCount(Object count);

  /// No description provided for @noVersesIn.
  ///
  /// In ar, this message translates to:
  /// **'لا آيات في «{name}» بعد'**
  String noVersesIn(Object name);

  /// No description provided for @longPressThenChoose.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطوّلاً على آية في الصفحة، ثم اختر «{name}».'**
  String longPressThenChoose(Object name);

  /// No description provided for @lastReadHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطوّلًا على الآية التي وصلت إليها، واختر «آخر قراءة» لتعود إليها من هنا.'**
  String get lastReadHint;

  /// No description provided for @kindLocked.
  ///
  /// In ar, this message translates to:
  /// **'{description}\nلا يمكن تغيير النوع لأن التصنيف يضم أكثر من آية.'**
  String kindLocked(Object description);

  /// No description provided for @surahMeta.
  ///
  /// In ar, this message translates to:
  /// **'الآيات {count}  ·  الصفحة {page}'**
  String surahMeta(Object count, Object page);

  /// No description provided for @khatmaRound.
  ///
  /// In ar, this message translates to:
  /// **'{name} · الختمة {round}'**
  String khatmaRound(Object name, Object round);

  /// No description provided for @khatmaProgress.
  ///
  /// In ar, this message translates to:
  /// **'{read} من {total} · الختم {end}'**
  String khatmaProgress(Object read, Object total, Object end);

  /// No description provided for @todayPages.
  ///
  /// In ar, this message translates to:
  /// **'{read}/{total} ص'**
  String todayPages(Object read, Object total);

  /// No description provided for @readUntilPage.
  ///
  /// In ar, this message translates to:
  /// **'قرأت حتى ص {page}'**
  String readUntilPage(Object page);

  /// No description provided for @khatmaFinishedOn.
  ///
  /// In ar, this message translates to:
  /// **'ختمت بحمد الله يوم {date}'**
  String khatmaFinishedOn(Object date);

  /// No description provided for @khatmaStartedEnds.
  ///
  /// In ar, this message translates to:
  /// **'بدأت {start} · الختم {end}'**
  String khatmaStartedEnds(Object start, Object end);

  /// No description provided for @ofPages.
  ///
  /// In ar, this message translates to:
  /// **'من {total} صفحة'**
  String ofPages(Object total);

  /// No description provided for @reminderAt.
  ///
  /// In ar, this message translates to:
  /// **'الساعة {time} · اضغط للتغيير'**
  String reminderAt(Object time);

  /// No description provided for @khatmaDoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'ختمت «{name}»'**
  String khatmaDoneTitle(Object name);

  /// No description provided for @khatmaAcceptedIn.
  ///
  /// In ar, this message translates to:
  /// **'تقبّل الله منك، في {days}'**
  String khatmaAcceptedIn(Object days);

  /// No description provided for @khatmaNextStarted.
  ///
  /// In ar, this message translates to:
  /// **'بدأت «الختمة {round}» تلقائيًا بنفس الإعدادات، وورد اليوم جاهز في «الختمات».'**
  String khatmaNextStarted(Object round);

  /// No description provided for @pagesRange.
  ///
  /// In ar, this message translates to:
  /// **'الصفحات {from}–{to}'**
  String pagesRange(Object from, Object to);

  /// No description provided for @aboutJuzDaily.
  ///
  /// In ar, this message translates to:
  /// **'حوالي {count} أجزاء يوميًا'**
  String aboutJuzDaily(Object count);

  /// No description provided for @khatmaPanelHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر المدة، ويُقسَّم لك المصحف وردًا يوميًا، ويُحسب ما تقرؤه تلقائيًا.'**
  String get khatmaPanelHint;

  /// No description provided for @finishedOn.
  ///
  /// In ar, this message translates to:
  /// **'ختمت {date}'**
  String finishedOn(Object date);

  /// No description provided for @khatmaPlanSummary.
  ///
  /// In ar, this message translates to:
  /// **'{pages} يوميًا ({juz})، وتختم بإذن الله يوم {date}'**
  String khatmaPlanSummary(Object pages, Object juz, Object date);

  /// No description provided for @fromPage.
  ///
  /// In ar, this message translates to:
  /// **'من الصفحة {page}'**
  String fromPage(Object page);

  /// No description provided for @surahAyahPage.
  ///
  /// In ar, this message translates to:
  /// **'سورة {surah} · آية {ayah} · ص {page}'**
  String surahAyahPage(Object surah, Object ayah, Object page);

  /// No description provided for @wordSurahAyah.
  ///
  /// In ar, this message translates to:
  /// **'الكلمة {word} · سورة {surah} · آية {ayah}'**
  String wordSurahAyah(Object word, Object surah, Object ayah);

  /// No description provided for @ayahNumber.
  ///
  /// In ar, this message translates to:
  /// **'آية {n}'**
  String ayahNumber(Object n);

  /// No description provided for @goToVerse.
  ///
  /// In ar, this message translates to:
  /// **'انتقل إلى {title} · الآية {ayah}'**
  String goToVerse(Object title, Object ayah);

  /// No description provided for @searchIntro.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة من آية أو اسم سورة، ولا حاجة للتشكيل أو الهمزات.\nوللانتقال مباشرة اكتب «٢:٢٥٥» أو «البقرة ٢٥٥».'**
  String get searchIntro;

  /// No description provided for @noResultsFor.
  ///
  /// In ar, this message translates to:
  /// **'لا نتائج لـ «{query}»'**
  String noResultsFor(Object query);

  /// No description provided for @wholeWordHint.
  ///
  /// In ar, this message translates to:
  /// **'البحث المطابق يطلب الكلمة كاملة. جرّب إيقافه للعثور على الكلمة داخل كلمات أخرى.'**
  String get wholeWordHint;

  /// No description provided for @restoreReadingMessage.
  ///
  /// In ar, this message translates to:
  /// **'تعود الألوان والتجويد وحجم الخط وتقليب الصفحات كما كانت أول مرة. علاماتك وملاحظاتك وختماتك لا تتغير.'**
  String get restoreReadingMessage;

  /// No description provided for @tafsirContinues.
  ///
  /// In ar, this message translates to:
  /// **'تابع التفسير · {ref}'**
  String tafsirContinues(Object ref);

  /// No description provided for @verseN.
  ///
  /// In ar, this message translates to:
  /// **'الآية {n}'**
  String verseN(Object n);

  /// No description provided for @shareMaxVerses.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى {max} آية في المشاركة'**
  String shareMaxVerses(Object max);

  /// No description provided for @shareNImages.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة {n} صور'**
  String shareNImages(Object n);

  /// No description provided for @descentOrder.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب نزولها {n}'**
  String descentOrder(Object n);

  /// No description provided for @surahWords.
  ///
  /// In ar, this message translates to:
  /// **'كلماتها {n}'**
  String surahWords(Object n);

  /// No description provided for @sourceLabel.
  ///
  /// In ar, this message translates to:
  /// **'المصدر: {source}'**
  String sourceLabel(Object source);

  /// No description provided for @myBooks.
  ///
  /// In ar, this message translates to:
  /// **'كتبي ({n})'**
  String myBooks(Object n);

  /// No description provided for @downloadTab.
  ///
  /// In ar, this message translates to:
  /// **'تحميل ({n})'**
  String downloadTab(Object n);

  /// No description provided for @tafsirAdded.
  ///
  /// In ar, this message translates to:
  /// **'تم تحميل {name} وإضافته'**
  String tafsirAdded(Object name);

  /// No description provided for @tasmeeWords.
  ///
  /// In ar, this message translates to:
  /// **'الكلمات {done} / {total}'**
  String tasmeeWords(Object done, Object total);

  /// No description provided for @tasmeeDownloadingModel.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تنزيل النموذج {percent}'**
  String tasmeeDownloadingModel(Object percent);

  /// No description provided for @tasmeeModelOnce.
  ///
  /// In ar, this message translates to:
  /// **'مرة واحدة · نحو {size} ميغابايت · يعمل دون إنترنت'**
  String tasmeeModelOnce(Object size);

  /// No description provided for @tasmeeVerseOf.
  ///
  /// In ar, this message translates to:
  /// **'الآية {verse} / {total}'**
  String tasmeeVerseOf(Object verse, Object total);

  /// No description provided for @teacherListenAgain.
  ///
  /// In ar, this message translates to:
  /// **'استمع مجددًا، يتلو القارئ الآية {verse}'**
  String teacherListenAgain(Object verse);

  /// No description provided for @teacherReading.
  ///
  /// In ar, this message translates to:
  /// **'يتلو القارئ الآية {verse} من {total}'**
  String teacherReading(Object verse, Object total);

  /// No description provided for @yourTurnStop.
  ///
  /// In ar, this message translates to:
  /// **'دورك الآن، اتلُ الآية {verse} ثم اضغط للإيقاف'**
  String yourTurnStop(Object verse);

  /// No description provided for @yourTurn.
  ///
  /// In ar, this message translates to:
  /// **'دورك الآن، اتلُ الآية {verse}'**
  String yourTurn(Object verse);

  /// No description provided for @pageDoneAccuracy.
  ///
  /// In ar, this message translates to:
  /// **'أتممت الصفحة · الدقة {acc}'**
  String pageDoneAccuracy(Object acc);

  /// No description provided for @continueFromVerse.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للمتابعة من الآية {verse}'**
  String continueFromVerse(Object verse);

  /// No description provided for @recitationDoneAccuracy.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل التسميع · الدقة {acc}'**
  String recitationDoneAccuracy(Object acc);

  /// No description provided for @mistakeIn.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في {kind}'**
  String mistakeIn(Object kind);

  /// No description provided for @expectedText.
  ///
  /// In ar, this message translates to:
  /// **'المتوقَّع: {text}'**
  String expectedText(Object text);

  /// No description provided for @spokenText.
  ///
  /// In ar, this message translates to:
  /// **'المنطوق: {text}'**
  String spokenText(Object text);

  /// No description provided for @stillMistakeIn.
  ///
  /// In ar, this message translates to:
  /// **'ما زال فيها خطأ في {kind}'**
  String stillMistakeIn(Object kind);

  /// No description provided for @modelOffline.
  ///
  /// In ar, this message translates to:
  /// **'التسميع يعمل دون إنترنت · نحو {size} ميغابايت'**
  String modelOffline(Object size);

  /// No description provided for @modelFrees.
  ///
  /// In ar, this message translates to:
  /// **'يُحرَّر نحو {size} ميغابايت، وتحتاج إلى تنزيله مجددًا قبل التسميع القادم.'**
  String modelFrees(Object size);

  /// No description provided for @modelDownloadOnce.
  ///
  /// In ar, this message translates to:
  /// **'يُنزَّل النموذج مرة واحدة (نحو {size} ميغابايت)، ثم يعمل التسميع دون إنترنت.'**
  String modelDownloadOnce(Object size);

  /// No description provided for @juzName.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {n}'**
  String juzName(Object n);

  /// No description provided for @hizbName.
  ///
  /// In ar, this message translates to:
  /// **'الحزب {n}'**
  String hizbName(Object n);

  /// No description provided for @hizbQuarter.
  ///
  /// In ar, this message translates to:
  /// **'ربع الحزب {n}'**
  String hizbQuarter(Object n);

  /// No description provided for @hizbHalf.
  ///
  /// In ar, this message translates to:
  /// **'نصف الحزب {n}'**
  String hizbHalf(Object n);

  /// No description provided for @hizbThreeQuarters.
  ///
  /// In ar, this message translates to:
  /// **'ثلاثة أرباع الحزب {n}'**
  String hizbThreeQuarters(Object n);

  /// No description provided for @commaSeparator.
  ///
  /// In ar, this message translates to:
  /// **'، '**
  String get commaSeparator;

  /// No description provided for @verseHeading.
  ///
  /// In ar, this message translates to:
  /// **'— الآية {n}:'**
  String verseHeading(Object n);

  /// No description provided for @qTheBeautifulNamesOfAllah.
  ///
  /// In ar, this message translates to:
  /// **'أسماء الله الحسنى'**
  String get qTheBeautifulNamesOfAllah;

  /// No description provided for @qGotIt.
  ///
  /// In ar, this message translates to:
  /// **'فهمت'**
  String get qGotIt;

  /// No description provided for @qShowAsAList.
  ///
  /// In ar, this message translates to:
  /// **'عرض كقائمة'**
  String get qShowAsAList;

  /// No description provided for @qShowAsPages.
  ///
  /// In ar, this message translates to:
  /// **'عرض بالتمرير الأفقي'**
  String get qShowAsPages;

  /// No description provided for @qAllAdhkarCompleted.
  ///
  /// In ar, this message translates to:
  /// **'تم إكمال جميع الأذكار'**
  String get qAllAdhkarCompleted;

  /// No description provided for @qMayAllahAcceptFromYou.
  ///
  /// In ar, this message translates to:
  /// **'تقبل الله منك'**
  String get qMayAllahAcceptFromYou;

  /// No description provided for @qMyAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'أذكاري المخصصة'**
  String get qMyAdhkar;

  /// No description provided for @qNoAdhkarAddedYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أذكار مضافة بعد'**
  String get qNoAdhkarAddedYet;

  /// No description provided for @qAddYourOwnAdhkarAnd.
  ///
  /// In ar, this message translates to:
  /// **'أضف أذكارك الخاصة وشاركها مع من تحب'**
  String get qAddYourOwnAdhkarAnd;

  /// No description provided for @qAddANewDhikr.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ذكر جديد'**
  String get qAddANewDhikr;

  /// No description provided for @qWriteTheDhikrHere.
  ///
  /// In ar, this message translates to:
  /// **'اكتب نص الذكر هنا...'**
  String get qWriteTheDhikrHere;

  /// No description provided for @qPleaseEnterTheDhikrText.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال نص الذكر'**
  String get qPleaseEnterTheDhikrText;

  /// No description provided for @qItsVirtueOptional.
  ///
  /// In ar, this message translates to:
  /// **'فضل الذكر (اختياري)'**
  String get qItsVirtueOptional;

  /// No description provided for @qSaveChanges.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديلات'**
  String get qSaveChanges;

  /// No description provided for @qEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get qEdit;

  /// No description provided for @qDhikrCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ الذكر'**
  String get qDhikrCopied;

  /// No description provided for @qAreYouSureYouWant.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف هذا الذكر؟'**
  String get qAreYouSureYouWant;

  /// No description provided for @qEditDhikr.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الذكر'**
  String get qEditDhikr;

  /// No description provided for @qEid.
  ///
  /// In ar, this message translates to:
  /// **'عيد'**
  String get qEid;

  /// No description provided for @qOccasion.
  ///
  /// In ar, this message translates to:
  /// **'مناسبة'**
  String get qOccasion;

  /// No description provided for @qRecommendedFast.
  ///
  /// In ar, this message translates to:
  /// **'صيام مستحب'**
  String get qRecommendedFast;

  /// No description provided for @qSunnah.
  ///
  /// In ar, this message translates to:
  /// **'سنة'**
  String get qSunnah;

  /// No description provided for @qTheHijriDateMayDiffer.
  ///
  /// In ar, this message translates to:
  /// **'قد يختلف التاريخ الهجري يوماً واحداً عن رؤية الهلال في بلدك.'**
  String get qTheHijriDateMayDiffer;

  /// No description provided for @qFastingIsRecommendedOnThis.
  ///
  /// In ar, this message translates to:
  /// **'يُستحب الصيام في هذا اليوم.'**
  String get qFastingIsRecommendedOnThis;

  /// No description provided for @qFriday.
  ///
  /// In ar, this message translates to:
  /// **'يوم الجمعة'**
  String get qFriday;

  /// No description provided for @qItIsRecommendedToRead.
  ///
  /// In ar, this message translates to:
  /// **'يُستحب قراءة سورة الكهف والإكثار من الصلاة على النبي ﷺ.'**
  String get qItIsRecommendedToRead;

  /// No description provided for @qNoSpecialOccasionsOnThis.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مناسبات خاصة في هذا اليوم.'**
  String get qNoSpecialOccasionsOnThis;

  /// No description provided for @qTomorrow.
  ///
  /// In ar, this message translates to:
  /// **'غداً'**
  String get qTomorrow;

  /// No description provided for @qInTwoDays.
  ///
  /// In ar, this message translates to:
  /// **'بعد يومين'**
  String get qInTwoDays;

  /// No description provided for @weekdaySatShort.
  ///
  /// In ar, this message translates to:
  /// **'السبت'**
  String get weekdaySatShort;

  /// No description provided for @weekdaySunShort.
  ///
  /// In ar, this message translates to:
  /// **'الأحد'**
  String get weekdaySunShort;

  /// No description provided for @weekdayMonShort.
  ///
  /// In ar, this message translates to:
  /// **'الاثنين'**
  String get weekdayMonShort;

  /// No description provided for @weekdayTueShort.
  ///
  /// In ar, this message translates to:
  /// **'الثلاثاء'**
  String get weekdayTueShort;

  /// No description provided for @weekdayWedShort.
  ///
  /// In ar, this message translates to:
  /// **'الأربعاء'**
  String get weekdayWedShort;

  /// No description provided for @weekdayThuShort.
  ///
  /// In ar, this message translates to:
  /// **'الخميس'**
  String get weekdayThuShort;

  /// No description provided for @weekdayFriShort.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة'**
  String get weekdayFriShort;

  /// No description provided for @qUpcomingOccasions.
  ///
  /// In ar, this message translates to:
  /// **'المناسبات القادمة'**
  String get qUpcomingOccasions;

  /// No description provided for @qRegularSunnahPrayers.
  ///
  /// In ar, this message translates to:
  /// **'السنن الرواتب'**
  String get qRegularSunnahPrayers;

  /// No description provided for @qNightPrayer.
  ///
  /// In ar, this message translates to:
  /// **'قيام الليل'**
  String get qNightPrayer;

  /// No description provided for @qQuranPortion.
  ///
  /// In ar, this message translates to:
  /// **'الورد القرآني'**
  String get qQuranPortion;

  /// No description provided for @qBackToThisMonth.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى هذا الشهر'**
  String get qBackToThisMonth;

  /// No description provided for @qVoluntaryActsAndAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'النوافل والأذكار'**
  String get qVoluntaryActsAndAdhkar;

  /// No description provided for @qMonthDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفصيل الشهر'**
  String get qMonthDetails;

  /// No description provided for @qCurrentStreak.
  ///
  /// In ar, this message translates to:
  /// **'السلسلة الحالية'**
  String get qCurrentStreak;

  /// No description provided for @qLongestStreak.
  ///
  /// In ar, this message translates to:
  /// **'أطول سلسلة'**
  String get qLongestStreak;

  /// No description provided for @qFullDaysThisMonth.
  ///
  /// In ar, this message translates to:
  /// **'أيام كاملة هذا الشهر'**
  String get qFullDaysThisMonth;

  /// No description provided for @qYourDayYouPrayedThem.
  ///
  /// In ar, this message translates to:
  /// **'يومك: أتممتَ صلواتك، تقبّل الله منك'**
  String get qYourDayYouPrayedThem;

  /// No description provided for @qYourDayTickWhatYou.
  ///
  /// In ar, this message translates to:
  /// **'يومك: علّم ما أدّيته'**
  String get qYourDayTickWhatYou;

  /// No description provided for @qDuasAndAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'الأدعية والأذكار'**
  String get qDuasAndAdhkar;

  /// No description provided for @qNotes2.
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات'**
  String get qNotes2;

  /// No description provided for @qAboutHajj.
  ///
  /// In ar, this message translates to:
  /// **'تعرّف على الحج'**
  String get qAboutHajj;

  /// No description provided for @qWhatIsHajj.
  ///
  /// In ar, this message translates to:
  /// **'ما هو الحج؟'**
  String get qWhatIsHajj;

  /// No description provided for @qItsRulingAndConditions.
  ///
  /// In ar, this message translates to:
  /// **'حكمه وشروطه'**
  String get qItsRulingAndConditions;

  /// No description provided for @qTimeOfHajj.
  ///
  /// In ar, this message translates to:
  /// **'زمن الحج'**
  String get qTimeOfHajj;

  /// No description provided for @qVirtueOfHajj.
  ///
  /// In ar, this message translates to:
  /// **'فضل الحج'**
  String get qVirtueOfHajj;

  /// No description provided for @qPillarsAndObligationsOfHajj.
  ///
  /// In ar, this message translates to:
  /// **'أركان الحج وواجباته'**
  String get qPillarsAndObligationsOfHajj;

  /// No description provided for @qPermitAndRegistration.
  ///
  /// In ar, this message translates to:
  /// **'التصريح والتسجيل'**
  String get qPermitAndRegistration;

  /// No description provided for @qNoHajjWithoutAPermit.
  ///
  /// In ar, this message translates to:
  /// **'لا حج بلا تصريح'**
  String get qNoHajjWithoutAPermit;

  /// No description provided for @qOfficialSources.
  ///
  /// In ar, this message translates to:
  /// **'المصادر الرسمية'**
  String get qOfficialSources;

  /// No description provided for @qNusukPlatform.
  ///
  /// In ar, this message translates to:
  /// **'منصة نسك'**
  String get qNusukPlatform;

  /// No description provided for @qMinistryOfHajjAndUmrah.
  ///
  /// In ar, this message translates to:
  /// **'وزارة الحج والعمرة'**
  String get qMinistryOfHajjAndUmrah;

  /// No description provided for @qHajjGuide.
  ///
  /// In ar, this message translates to:
  /// **'دليل الحاج'**
  String get qHajjGuide;

  /// No description provided for @qLearnHajjBeforeYouTravel.
  ///
  /// In ar, this message translates to:
  /// **'تعلّم الحج قبل أن تسافر'**
  String get qLearnHajjBeforeYouTravel;

  /// No description provided for @qASimpleReferenceForAll.
  ///
  /// In ar, this message translates to:
  /// **'مرجع مبسّط لكل الأعمار، يشرح المناسك يوماً بيوم بأدلتها.'**
  String get qASimpleReferenceForAll;

  /// No description provided for @qReadItAtHomeAt.
  ///
  /// In ar, this message translates to:
  /// **'اقرأه في بيتك وأنت مرتاح، وأثناء الحج اترك هاتفك في جيبك وتفرّغ للعبادة.'**
  String get qReadItAtHomeAt;

  /// No description provided for @qFirstStep.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة الأولى'**
  String get qFirstStep;

  /// No description provided for @qChooseYourTypeOfHajj.
  ///
  /// In ar, this message translates to:
  /// **'اختر نسكك أولاً'**
  String get qChooseYourTypeOfHajj;

  /// No description provided for @qTamattuQiranOrIfradIt.
  ///
  /// In ar, this message translates to:
  /// **'التمتع أو القِران أو الإفراد، وهو يحدد ما تفعله بعده'**
  String get qTamattuQiranOrIfradIt;

  /// No description provided for @qHajjAtAGlance.
  ///
  /// In ar, this message translates to:
  /// **'الحج في نظرة'**
  String get qHajjAtAGlance;

  /// No description provided for @qTheseAreTheStagesOf.
  ///
  /// In ar, this message translates to:
  /// **'هذه مراحل الحج بالترتيب. اضغط على أي مرحلة لتقرأ شرحها.'**
  String get qTheseAreTheStagesOf;

  /// No description provided for @qLearnMore.
  ///
  /// In ar, this message translates to:
  /// **'تعرّف أكثر'**
  String get qLearnMore;

  /// No description provided for @qItsRulingVirtuePillarsAnd.
  ///
  /// In ar, this message translates to:
  /// **'حكمه وفضله وأركانه وواجباته'**
  String get qItsRulingVirtuePillarsAnd;

  /// No description provided for @qWhatYouNeedBeforeBooking.
  ///
  /// In ar, this message translates to:
  /// **'ما تحتاجه قبل أن تحجز'**
  String get qWhatYouNeedBeforeBooking;

  /// No description provided for @qWhereDoIEnterIhram.
  ///
  /// In ar, this message translates to:
  /// **'من أين أحرم؟'**
  String get qWhereDoIEnterIhram;

  /// No description provided for @qTheMiqatForWhereYou.
  ///
  /// In ar, this message translates to:
  /// **'الميقات المناسب لجهة قدومك'**
  String get qTheMiqatForWhereYou;

  /// No description provided for @qIhramProhibitions.
  ///
  /// In ar, this message translates to:
  /// **'محظورات الإحرام'**
  String get qIhramProhibitions;

  /// No description provided for @qWhatIsForbiddenInIhram.
  ///
  /// In ar, this message translates to:
  /// **'ما يُمنع على المحرم وما يجوز له'**
  String get qWhatIsForbiddenInIhram;

  /// No description provided for @qSpecialRulingsAndFidya.
  ///
  /// In ar, this message translates to:
  /// **'أحكام خاصة والفدية'**
  String get qSpecialRulingsAndFidya;

  /// No description provided for @qWomenTheSickTheSacrifice.
  ///
  /// In ar, this message translates to:
  /// **'المرأة والمريض والهدي والفدية'**
  String get qWomenTheSickTheSacrifice;

  /// No description provided for @qCommonMistakes.
  ///
  /// In ar, this message translates to:
  /// **'الأخطاء الشائعة'**
  String get qCommonMistakes;

  /// No description provided for @qMistakesManyPeopleMakeAnd.
  ///
  /// In ar, this message translates to:
  /// **'أخطاء يقع فيها كثيرون وصوابها'**
  String get qMistakesManyPeopleMakeAnd;

  /// No description provided for @qPackingList.
  ///
  /// In ar, this message translates to:
  /// **'قائمة التجهيز'**
  String get qPackingList;

  /// No description provided for @qWhatToTakeBeforeYou.
  ///
  /// In ar, this message translates to:
  /// **'ما تحتاج حمله قبل السفر'**
  String get qWhatToTakeBeforeYou;

  /// No description provided for @qShareAPrintableSummary.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة ملخص للطباعة'**
  String get qShareAPrintableSummary;

  /// No description provided for @qTypesOfHajj.
  ///
  /// In ar, this message translates to:
  /// **'أنواع الحج'**
  String get qTypesOfHajj;

  /// No description provided for @qHowToPerformIt.
  ///
  /// In ar, this message translates to:
  /// **'كيف تؤديه'**
  String get qHowToPerformIt;

  /// No description provided for @qSacrificeHady.
  ///
  /// In ar, this message translates to:
  /// **'الهدي'**
  String get qSacrificeHady;

  /// No description provided for @qLeavingIhram.
  ///
  /// In ar, this message translates to:
  /// **'التحلل'**
  String get qLeavingIhram;

  /// No description provided for @qBest.
  ///
  /// In ar, this message translates to:
  /// **'الأفضل'**
  String get qBest;

  /// No description provided for @qTarwiyah.
  ///
  /// In ar, this message translates to:
  /// **'التروية'**
  String get qTarwiyah;

  /// No description provided for @qArafah.
  ///
  /// In ar, this message translates to:
  /// **'عرفة'**
  String get qArafah;

  /// No description provided for @qMuzdalifah.
  ///
  /// In ar, this message translates to:
  /// **'مزدلفة'**
  String get qMuzdalifah;

  /// No description provided for @qDayOfSacrifice.
  ///
  /// In ar, this message translates to:
  /// **'يوم النحر'**
  String get qDayOfSacrifice;

  /// No description provided for @qTashreeq.
  ///
  /// In ar, this message translates to:
  /// **'التشريق'**
  String get qTashreeq;

  /// No description provided for @qFarewell.
  ///
  /// In ar, this message translates to:
  /// **'الوداع'**
  String get qFarewell;

  /// No description provided for @qHisnAlMuslim.
  ///
  /// In ar, this message translates to:
  /// **'حُصن المسلم'**
  String get qHisnAlMuslim;

  /// No description provided for @qMakkahLiveHolyQuran.
  ///
  /// In ar, this message translates to:
  /// **'بث مكة المكرمة - قرآن كريم'**
  String get qMakkahLiveHolyQuran;

  /// No description provided for @qLiveFromMasjidAlHaram.
  ///
  /// In ar, this message translates to:
  /// **'بث مباشر من المسجد الحرام بمكة المكرمة'**
  String get qLiveFromMasjidAlHaram;

  /// No description provided for @qMadinahLiveSunnahChannel.
  ///
  /// In ar, this message translates to:
  /// **'بث المدينة المنورة - السنة النبوية'**
  String get qMadinahLiveSunnahChannel;

  /// No description provided for @qLiveSunnahChannelFromThe.
  ///
  /// In ar, this message translates to:
  /// **'بث مباشر لقناة السنة النبوية من المسجد النبوي بالمدينة المنورة'**
  String get qLiveSunnahChannelFromThe;

  /// No description provided for @qNoInternetConnectionPleaseCheck.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت، يرجى التحقق من الشبكة'**
  String get qNoInternetConnectionPleaseCheck;

  /// No description provided for @qNoInternetConnection.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت'**
  String get qNoInternetConnection;

  /// No description provided for @qLiveStream.
  ///
  /// In ar, this message translates to:
  /// **'البث المباشر'**
  String get qLiveStream;

  /// No description provided for @qChooseAChannel.
  ///
  /// In ar, this message translates to:
  /// **'اختر القناة'**
  String get qChooseAChannel;

  /// No description provided for @qReloadTheStream.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تحميل البث'**
  String get qReloadTheStream;

  /// No description provided for @qTryAgain.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get qTryAgain;

  /// No description provided for @qLive.
  ///
  /// In ar, this message translates to:
  /// **'مباشر'**
  String get qLive;

  /// No description provided for @qSearchForAProphet.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن نبي...'**
  String get qSearchForAProphet;

  /// No description provided for @qNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج'**
  String get qNoResults;

  /// No description provided for @qTheWholeStoryWasCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ القصة بالكامل'**
  String get qTheWholeStoryWasCopied;

  /// No description provided for @qTheStory.
  ///
  /// In ar, this message translates to:
  /// **'القصة'**
  String get qTheStory;

  /// No description provided for @qLessons.
  ///
  /// In ar, this message translates to:
  /// **'الدروس والعبَر'**
  String get qLessons;

  /// No description provided for @qLessonsDrawnFromTheStory.
  ///
  /// In ar, this message translates to:
  /// **'دروس مستخلصة من نص القصة أعلاه'**
  String get qLessonsDrawnFromTheStory;

  /// No description provided for @qCopyTheStory.
  ///
  /// In ar, this message translates to:
  /// **'نسخ القصة'**
  String get qCopyTheStory;

  /// No description provided for @qPrevious.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get qPrevious;

  /// No description provided for @qNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get qNext;

  /// No description provided for @qSource.
  ///
  /// In ar, this message translates to:
  /// **'المصدر'**
  String get qSource;

  /// No description provided for @qBeingSourced.
  ///
  /// In ar, this message translates to:
  /// **'قيد التوثيق'**
  String get qBeingSourced;

  /// No description provided for @qAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get qAll;

  /// No description provided for @qFavourites2.
  ///
  /// In ar, this message translates to:
  /// **'المفضلة'**
  String get qFavourites2;

  /// No description provided for @qReciters.
  ///
  /// In ar, this message translates to:
  /// **'القراء'**
  String get qReciters;

  /// No description provided for @qVariousRecitations.
  ///
  /// In ar, this message translates to:
  /// **'تلاوات متنوعة'**
  String get qVariousRecitations;

  /// No description provided for @qAdhkarAndCalm.
  ///
  /// In ar, this message translates to:
  /// **'أذكار وسكينة'**
  String get qAdhkarAndCalm;

  /// No description provided for @qTafsirAndSciences.
  ///
  /// In ar, this message translates to:
  /// **'تفسير وعلوم'**
  String get qTafsirAndSciences;

  /// No description provided for @qTranslationsOfMeanings.
  ///
  /// In ar, this message translates to:
  /// **'ترجمات المعاني'**
  String get qTranslationsOfMeanings;

  /// No description provided for @qNoFavouriteStations.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إذاعات في المفضلة'**
  String get qNoFavouriteStations;

  /// No description provided for @qTapTheHeartBesideAny.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على القلب بجانب أي إذاعة لتجدها هنا.'**
  String get qTapTheHeartBesideAny;

  /// No description provided for @qTryAnotherSearchWordOr.
  ///
  /// In ar, this message translates to:
  /// **'جرّب كلمة بحث أخرى أو غيّر التصنيف.'**
  String get qTryAnotherSearchWordOr;

  /// No description provided for @qSearchForAReciterOr.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن قارئ أو إذاعة'**
  String get qSearchForAReciterOr;

  /// No description provided for @qConnecting.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الاتصال…'**
  String get qConnecting;

  /// No description provided for @qLoading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل…'**
  String get qLoading;

  /// No description provided for @qCouldNotPlay.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التشغيل'**
  String get qCouldNotPlay;

  /// No description provided for @qTapPlayOrChooseFrom.
  ///
  /// In ar, this message translates to:
  /// **'اضغط تشغيل أو اختر من القائمة'**
  String get qTapPlayOrChooseFrom;

  /// No description provided for @qPreviousStation.
  ///
  /// In ar, this message translates to:
  /// **'الإذاعة السابقة'**
  String get qPreviousStation;

  /// No description provided for @qNextStation.
  ///
  /// In ar, this message translates to:
  /// **'الإذاعة التالية'**
  String get qNextStation;

  /// No description provided for @qSleepTimerCancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء مؤقت النوم'**
  String get qSleepTimerCancelled;

  /// No description provided for @qReadyToPlay.
  ///
  /// In ar, this message translates to:
  /// **'جاهز للتشغيل'**
  String get qReadyToPlay;

  /// No description provided for @qNoConnection.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال'**
  String get qNoConnection;

  /// No description provided for @qChooseAStationToListen.
  ///
  /// In ar, this message translates to:
  /// **'اختر إذاعة للاستماع'**
  String get qChooseAStationToListen;

  /// No description provided for @qNoInternetConnectionTheStream.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. سيعود البث تلقائياً عند توفر الاتصال.'**
  String get qNoInternetConnectionTheStream;

  /// No description provided for @qCouldNotConnectToThis.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال بهذه الإذاعة. حاول مرة أخرى أو اختر إذاعة أخرى.'**
  String get qCouldNotConnectToThis;

  /// No description provided for @qSleepTimer.
  ///
  /// In ar, this message translates to:
  /// **'مؤقت النوم'**
  String get qSleepTimer;

  /// No description provided for @qRemoveFromFavourites2.
  ///
  /// In ar, this message translates to:
  /// **'إزالة من المفضلة'**
  String get qRemoveFromFavourites2;

  /// No description provided for @qAddToFavourites2.
  ///
  /// In ar, this message translates to:
  /// **'إضافة إلى المفضلة'**
  String get qAddToFavourites2;

  /// No description provided for @q1Hour.
  ///
  /// In ar, this message translates to:
  /// **'ساعة'**
  String get q1Hour;

  /// No description provided for @q2Hours.
  ///
  /// In ar, this message translates to:
  /// **'ساعتان'**
  String get q2Hours;

  /// No description provided for @q15Hours.
  ///
  /// In ar, this message translates to:
  /// **'ساعة ونصف'**
  String get q15Hours;

  /// No description provided for @qTheStreamFadesOutAfter.
  ///
  /// In ar, this message translates to:
  /// **'يتوقف البث تدريجياً بعد المدة التي تختارها.'**
  String get qTheStreamFadesOutAfter;

  /// No description provided for @qCancelTheTimer.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء المؤقت'**
  String get qCancelTheTimer;

  /// No description provided for @qByLandOrSea.
  ///
  /// In ar, this message translates to:
  /// **'براً وبحراً'**
  String get qByLandOrSea;

  /// No description provided for @qByAir.
  ///
  /// In ar, this message translates to:
  /// **'جواً'**
  String get qByAir;

  /// No description provided for @qLivingNearby.
  ///
  /// In ar, this message translates to:
  /// **'مقيم قريب'**
  String get qLivingNearby;

  /// No description provided for @qForEveryone.
  ///
  /// In ar, this message translates to:
  /// **'على الجميع'**
  String get qForEveryone;

  /// No description provided for @qForMenOnly.
  ///
  /// In ar, this message translates to:
  /// **'على الرجال فقط'**
  String get qForMenOnly;

  /// No description provided for @qForWomenOnly.
  ///
  /// In ar, this message translates to:
  /// **'على النساء فقط'**
  String get qForWomenOnly;

  /// No description provided for @qAboutUmrah.
  ///
  /// In ar, this message translates to:
  /// **'تعرّف على العمرة'**
  String get qAboutUmrah;

  /// No description provided for @qWhatIsUmrah.
  ///
  /// In ar, this message translates to:
  /// **'ما هي العمرة؟'**
  String get qWhatIsUmrah;

  /// No description provided for @qVirtueOfUmrah.
  ///
  /// In ar, this message translates to:
  /// **'فضل العمرة'**
  String get qVirtueOfUmrah;

  /// No description provided for @qWhatUmrahIsMadeOf.
  ///
  /// In ar, this message translates to:
  /// **'مما تتكوّن العمرة'**
  String get qWhatUmrahIsMadeOf;

  /// No description provided for @qWhenIsItDoneAnd.
  ///
  /// In ar, this message translates to:
  /// **'متى تؤدّى وكم تستغرق؟'**
  String get qWhenIsItDoneAnd;

  /// No description provided for @qEachDirectionHasAMiqat.
  ///
  /// In ar, this message translates to:
  /// **'لكل جهة ميقات حدّده النبي ﷺ. كيف ستصل إلى مكة؟'**
  String get qEachDirectionHasAMiqat;

  /// No description provided for @qTheFiveMiqats.
  ///
  /// In ar, this message translates to:
  /// **'المواقيت الخمسة'**
  String get qTheFiveMiqats;

  /// No description provided for @qAnIllustrationOfDirectionsNot.
  ///
  /// In ar, this message translates to:
  /// **'مخطط توضيحي للاتجاهات وليس بمقياس رسم. اضغط على ميقات لتفاصيله.'**
  String get qAnIllustrationOfDirectionsNot;

  /// No description provided for @qOrChooseWhereYouAre.
  ///
  /// In ar, this message translates to:
  /// **'أو اختر من أين أنت قادم'**
  String get qOrChooseWhereYouAre;

  /// No description provided for @qWhereDoYouLive.
  ///
  /// In ar, this message translates to:
  /// **'أين تقيم؟'**
  String get qWhereDoYouLive;

  /// No description provided for @qTheBasisOfTheMiqats.
  ///
  /// In ar, this message translates to:
  /// **'الأصل في المواقيت'**
  String get qTheBasisOfTheMiqats;

  /// No description provided for @qWhatIsAllowedInIhram.
  ///
  /// In ar, this message translates to:
  /// **'ما يجوز للمحرم'**
  String get qWhatIsAllowedInIhram;

  /// No description provided for @qUmrahAtAGlance.
  ///
  /// In ar, this message translates to:
  /// **'العمرة في نظرة'**
  String get qUmrahAtAGlance;

  /// No description provided for @qTheseAreTheRitesOf.
  ///
  /// In ar, this message translates to:
  /// **'هذه مناسك العمرة بالترتيب. اضغط على أي منسك لتقرأ شرحه.'**
  String get qTheseAreTheRitesOf;

  /// No description provided for @qItsMeaningVirtueAndPillars.
  ///
  /// In ar, this message translates to:
  /// **'معناها وفضلها وأركانها'**
  String get qItsMeaningVirtueAndPillars;

  /// No description provided for @qHowToPerformIt2.
  ///
  /// In ar, this message translates to:
  /// **'كيف تؤديها'**
  String get qHowToPerformIt2;

  /// No description provided for @qYourMiqat.
  ///
  /// In ar, this message translates to:
  /// **'ميقاتك'**
  String get qYourMiqat;

  /// No description provided for @qNorth.
  ///
  /// In ar, this message translates to:
  /// **'الشمال ↑'**
  String get qNorth;

  /// No description provided for @qMakkah.
  ///
  /// In ar, this message translates to:
  /// **'مكة'**
  String get qMakkah;

  /// No description provided for @qClearTheTicks.
  ///
  /// In ar, this message translates to:
  /// **'مسح العلامات'**
  String get qClearTheTicks;

  /// No description provided for @qUntickAllItems.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد إلغاء تحديد كل العناصر؟'**
  String get qUntickAllItems;

  /// No description provided for @qAllReadyHaveAnEasy.
  ///
  /// In ar, this message translates to:
  /// **'كل شيء جاهز، سفراً ميسّراً'**
  String get qAllReadyHaveAnEasy;

  /// No description provided for @qYourPacking.
  ///
  /// In ar, this message translates to:
  /// **'تجهيزاتك'**
  String get qYourPacking;

  /// No description provided for @qLargerText.
  ///
  /// In ar, this message translates to:
  /// **'تكبير الخط'**
  String get qLargerText;

  /// No description provided for @qSmallerText.
  ///
  /// In ar, this message translates to:
  /// **'تصغير الخط'**
  String get qSmallerText;

  /// No description provided for @qLearnUmrahBeforeYouTravel.
  ///
  /// In ar, this message translates to:
  /// **'تعلّم العمرة قبل أن تسافر'**
  String get qLearnUmrahBeforeYouTravel;

  /// No description provided for @qASimpleInteractiveReferenceExplaining.
  ///
  /// In ar, this message translates to:
  /// **'مرجع مبسّط تفاعلي، يشرح المناسك بالترتيب بأدلتها.'**
  String get qASimpleInteractiveReferenceExplaining;

  /// No description provided for @qReadItAtHomeAt2.
  ///
  /// In ar, this message translates to:
  /// **'اقرأه في بيتك وأنت مرتاح، وأثناء العمرة اترك هاتفك في جيبك وتفرّغ للعبادة.'**
  String get qReadItAtHomeAt2;

  /// No description provided for @qYouFinishedTheGuide.
  ///
  /// In ar, this message translates to:
  /// **'انتهيت من الدليل'**
  String get qYouFinishedTheGuide;

  /// No description provided for @qKnowingTheseMistakesBeforeYou.
  ///
  /// In ar, this message translates to:
  /// **'معرفة هذه الأخطاء قبل السفر تُجنّبك الوقوع فيها.'**
  String get qKnowingTheseMistakesBeforeYou;

  /// No description provided for @qMistake.
  ///
  /// In ar, this message translates to:
  /// **'الخطأ'**
  String get qMistake;

  /// No description provided for @qCorrect.
  ///
  /// In ar, this message translates to:
  /// **'الصواب'**
  String get qCorrect;

  /// No description provided for @qIhram.
  ///
  /// In ar, this message translates to:
  /// **'الإحرام'**
  String get qIhram;

  /// No description provided for @qEnteringTheHaram.
  ///
  /// In ar, this message translates to:
  /// **'دخول الحرم'**
  String get qEnteringTheHaram;

  /// No description provided for @qTawaf.
  ///
  /// In ar, this message translates to:
  /// **'الطواف'**
  String get qTawaf;

  /// No description provided for @qTwoRakAhsOfTawaf.
  ///
  /// In ar, this message translates to:
  /// **'ركعتا الطواف'**
  String get qTwoRakAhsOfTawaf;

  /// No description provided for @qSaI.
  ///
  /// In ar, this message translates to:
  /// **'السعي'**
  String get qSaI;

  /// No description provided for @qShorteningTheHair.
  ///
  /// In ar, this message translates to:
  /// **'التقصير'**
  String get qShorteningTheHair;

  /// No description provided for @qPillar.
  ///
  /// In ar, this message translates to:
  /// **'ركن'**
  String get qPillar;

  /// No description provided for @gregorianTwoMonths.
  ///
  /// In ar, this message translates to:
  /// **'{from} - {to} {year} م'**
  String gregorianTwoMonths(Object from, Object to, Object year);

  /// No description provided for @inDays.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, few{بعد {count} أيام} other{بعد {count} يوماً}}'**
  String inDays(int count);

  /// No description provided for @weekdayGregorianDate.
  ///
  /// In ar, this message translates to:
  /// **'{weekday} {day} {month} {year} م'**
  String weekdayGregorianDate(
    Object weekday,
    Object day,
    Object month,
    Object year,
  );

  /// No description provided for @hajjStage.
  ///
  /// In ar, this message translates to:
  /// **'{day} · المرحلة {n} من {total}'**
  String hajjStage(Object day, Object n, Object total);

  /// No description provided for @externalSiteWarning.
  ///
  /// In ar, this message translates to:
  /// **'يفتح الزر موقعاً خارجياً. تأكد من أنك على الموقع الرسمي قبل إدخال أي بيانات أو دفع أي مبلغ.'**
  String get externalSiteWarning;

  /// No description provided for @talbiyahSay.
  ///
  /// In ar, this message translates to:
  /// **'تقول عند الإحرام: {talbiyah}'**
  String talbiyahSay(Object talbiyah);

  /// No description provided for @storyUnderReview.
  ///
  /// In ar, this message translates to:
  /// **'نص هذه القصة قيد المراجعة، وسيُستبدل بنص موثّق من كتب أهل العلم مع ذكر المصدر. ما يُنقل من القصص هنا يجب مراجعته على المصادر المعتمدة.'**
  String get storyUnderReview;

  /// No description provided for @sourceBookAuthor.
  ///
  /// In ar, this message translates to:
  /// **'المصدر: {book} - {author}'**
  String sourceBookAuthor(Object book, Object author);

  /// No description provided for @radioStopsIn.
  ///
  /// In ar, this message translates to:
  /// **'سيتوقف البث بعد {minutes} دقيقة'**
  String radioStopsIn(Object minutes);

  /// No description provided for @minutesShort.
  ///
  /// In ar, this message translates to:
  /// **'{minutes} دقيقة'**
  String minutesShort(Object minutes);

  /// No description provided for @umrahStep.
  ///
  /// In ar, this message translates to:
  /// **'المنسك {n} من {total}'**
  String umrahStep(Object n, Object total);

  /// No description provided for @evidenceLabel.
  ///
  /// In ar, this message translates to:
  /// **'الدليل: {evidence}'**
  String evidenceLabel(Object evidence);

  /// No description provided for @guideDisclaimer.
  ///
  /// In ar, this message translates to:
  /// **'المحتوى ملخّص من القرآن والسنة وإرشادات وزارة الحج والعمرة وفتاوى أهل العلم. وللمسائل الخاصة بحالتك راجع أهل العلم الثقات.'**
  String get guideDisclaimer;

  /// No description provided for @nextTitle.
  ///
  /// In ar, this message translates to:
  /// **'التالي: {title}'**
  String nextTitle(Object title);

  /// No description provided for @fullDateFormat.
  ///
  /// In ar, this message translates to:
  /// **'EEEE، d MMMM yyyy'**
  String get fullDateFormat;

  /// No description provided for @translationSource.
  ///
  /// In ar, this message translates to:
  /// **'الترجمة: {source}'**
  String translationSource(String source);

  /// No description provided for @arabicOnlyNotice.
  ///
  /// In ar, this message translates to:
  /// **'هذا المحتوى متوفر بالعربية حالياً.'**
  String get arabicOnlyNotice;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return L10nAr();
    case 'en':
      return L10nEn();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
