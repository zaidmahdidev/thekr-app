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
