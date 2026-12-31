// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class L10nAr extends L10n {
  L10nAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'ذِكر';

  @override
  String get timeAm => 'ص';

  @override
  String get timePm => 'م';

  @override
  String get themeEmerald => 'الزمردي (الافتراضي)';

  @override
  String get themeDesert => 'الصحراوي الدافئ';

  @override
  String get themeForest => 'الزيتي الهادئ';

  @override
  String get settingsMorningOn => 'تم تفعيل تذكير أذكار الصباح';

  @override
  String get settingsMorningOff => 'تم إلغاء تذكير أذكار الصباح';

  @override
  String get settingsEveningOn => 'تم تفعيل تذكير أذكار المساء';

  @override
  String get settingsEveningOff => 'تم إلغاء تذكير أذكار المساء';

  @override
  String get settingsKahfOn => 'تم تفعيل تذكير سورة الكهف';

  @override
  String get settingsKahfOff => 'تم إلغاء تذكير سورة الكهف';

  @override
  String get settingsWirdOn => 'تم تفعيل تذكير الورد اليومي';

  @override
  String get settingsWirdOff => 'تم إلغاء تذكير الورد اليومي';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLookSection => 'المظهر والتخصيص';

  @override
  String get settingsDarkMode => 'الوضع الليلي';

  @override
  String get commonOn => 'مفعل';

  @override
  String get commonOff => 'متوقف';

  @override
  String get settingsAppColors => 'ألوان التطبيق';

  @override
  String get settingsReadingFontSize => 'حجم الخط في القراءة';

  @override
  String settingsFontPoints(int size) {
    return '$size نقطة';
  }

  @override
  String get settingsHomeLayout => 'ترتيب الشاشة الرئيسية';

  @override
  String get settingsHomeLayoutHint => 'تحكم في مكان ظهور العناصر في الرئيسية';

  @override
  String get settingsShareCard => 'بطاقة المشاركة';

  @override
  String get settingsShareCardHint => 'تخصيص شكل ومحتوى بطاقة المشاركة';

  @override
  String get settingsMyAdhkar => 'أذكاري الخاصة';

  @override
  String get settingsMyAdhkarHint => 'أضف أذكارك الشخصية وشاركها';

  @override
  String get settingsAlertsSection => 'التنبيهات والأذان';

  @override
  String get settingsPrayerAlerts => 'تنبيه الصلوات';

  @override
  String get settingsPrayerAlertsHint =>
      'تخصيص تنبيه الأذان لكل صلاة بشكل منفصل واختيار صوت المؤذن.';

  @override
  String get duroodTitle => 'التذكير بالصلاة على النبي';

  @override
  String get reminderOff => 'التذكير متوقف';

  @override
  String get duroodHalfHour => 'كل نصف ساعة';

  @override
  String get duroodHour => 'كل ساعة';

  @override
  String get duroodFriday => 'يوم الجمعة فقط';

  @override
  String get duroodDaily => 'مرة يومياً';

  @override
  String duroodEveryHours(int hours) {
    return 'كل $hours ساعات';
  }

  @override
  String get morningAdhkar => 'أذكار الصباح';

  @override
  String get reminderDaily => 'تذكير يومي';

  @override
  String get eveningAdhkar => 'أذكار المساء';

  @override
  String get settingsWirdReminder => 'تذكير الورد اليومي';

  @override
  String get settingsKahfReminder => 'تذكير سورة الكهف';

  @override
  String get settingsKahfWhen => 'كل يوم جمعة صباحاً';

  @override
  String get settingsSupportSection => 'الدعم والمعلومات';

  @override
  String get settingsRate => 'تقييم التطبيق';

  @override
  String get settingsContact => 'تواصل معنا';

  @override
  String get settingsContactMessage =>
      'السلام عليكم، لدي استفسار بخصوص تطبيق ذكر';

  @override
  String get settingsPrivacy => 'سياسة الخصوصية';

  @override
  String get settingsShareApp => 'شارك التطبيق';

  @override
  String get settingsMadeBy => 'تم التطوير بكل ❤️ بواسطة';

  @override
  String settingsVersion(String version) {
    return 'إصدار $version';
  }

  @override
  String get themeEmeraldHint => 'أناقة الزمرد مع لمسات ذهبية مشرقة';

  @override
  String get themeDesertHint => 'دفء ألوان الصحراء والرمال الذهبية';

  @override
  String get themeForestHint => 'سكينة الطبيعة بدرجات الزيتي والزيتوني';

  @override
  String get themePickHint => 'اختر الطابع اللوني المفضل لواجهة التطبيق';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get prayerTimes => 'مواقيت الصلاة';

  @override
  String get homeDailyInspiration => 'إلهامات يومية';

  @override
  String get homeMainServices => 'الخدمات الأساسية';

  @override
  String get homeTodayPrayers => 'صلواتك اليوم';

  @override
  String get homeDynamicSections => 'أقسام متنوعة (الجمعة/الصيام)';

  @override
  String get shareTheApp => 'مشاركة التطبيق';

  @override
  String get templateClassic => 'الكلاسيكي الهادئ';

  @override
  String get templateLuxury => 'الداكن الفاخر';

  @override
  String get templateSpiritual => 'الروحاني الحديث';

  @override
  String get templateEmerald => 'الزمردي';

  @override
  String get templateDawn => 'الفجر';

  @override
  String get templateMinimal => 'البسيط';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get ratioSquare => 'مربع';

  @override
  String get ratioPortrait => 'عمودي';

  @override
  String get ratioStory => 'ستوري';

  @override
  String get homeLayoutSave => 'حفظ الترتيب';

  @override
  String get commonDefault => 'الافتراضي';

  @override
  String get homeLayoutHint =>
      'قم بسحب العناصر وترتيبها حسب رغبتك، سيظهر هذا الترتيب في الشاشة الرئيسية.';

  @override
  String get shareTabText => 'النص';

  @override
  String get shareTabTemplate => 'القالب';

  @override
  String get shareTabFormat => 'التنسيق';

  @override
  String get shareDefaultSource => 'سورة البقرة - آية 152';

  @override
  String get shareWriteFirst => 'يرجى كتابة نص أولاً';

  @override
  String get textCopied => 'تم نسخ النص';

  @override
  String get shareWriteHere => 'اكتب نصك هنا...';

  @override
  String get copyText => 'نسخ النص';

  @override
  String get shareAsText => 'مشاركة كنص';

  @override
  String get shareAsImage => 'مشاركة كصورة';

  @override
  String get shareScanQr => 'امسح الكود لتحميل التطبيق';

  @override
  String get shareAppHint =>
      'انسخ الرابط أو شاركه مباشرة عبر تطبيقات التواصل الاجتماعي لنشر الخير';

  @override
  String get shareAppNow => 'مشاركة التطبيق الآن';

  @override
  String get copyLink => 'نسخ الرابط';

  @override
  String get shareLinkCopied => 'تم نسخ رابط التطبيق';

  @override
  String get athanVoice => 'صوت المؤذن';

  @override
  String get athanVoiceHint => 'اضغط ▶ للاستماع، واضغط على الصف لاختياره.';

  @override
  String get commonSelected => 'المختار';

  @override
  String get commonStop => 'إيقاف';

  @override
  String get commonListen => 'استماع';

  @override
  String get duroodHint =>
      'اختر معدل تكرار التذكير الذي يناسبك، الإشعارات ستعمل في الخلفية لتذكيرك دائماً.';

  @override
  String get duroodThreeHours => 'كل 3 ساعات';

  @override
  String get duroodSixHours => 'كل 6 ساعات';

  @override
  String get duroodStop => 'إيقاف التذكير';

  @override
  String fontDefaultValue(int size) {
    return 'الافتراضي ($size)';
  }

  @override
  String get commonDone => 'تم';

  @override
  String get shareImageShape => 'شكل الصورة';

  @override
  String get fontSize => 'حجم الخط';

  @override
  String get shareShowSignature => 'إظهار توقيع التطبيق';

  @override
  String surahAyahRef(Object surah, Object ayah) {
    return 'سورة $surah - آية $ayah';
  }

  @override
  String get shareRandomAyah => 'آية عشوائية';

  @override
  String get shareHadith => 'حديث';

  @override
  String get shareDhikr => 'ذكر';

  @override
  String get shareTextHint => 'اكتب آية أو حديثاً أو خاطرة إيمانية...';

  @override
  String get shareSourceHint => 'المصدر (اختياري) مثل: سورة البقرة - آية 152';

  @override
  String get accountUnavailable => 'الخدمة غير متاحة الآن، حاول لاحقاً';

  @override
  String get accountSignInFailed =>
      'تعذّر تسجيل الدخول، تأكد من الإنترنت وحاول مجدداً';

  @override
  String get accountMine => 'حسابي';

  @override
  String get accountSaveData => 'احفظ بياناتك';

  @override
  String get accountSaveDataHint =>
      'اختياري. تبقى أذكارك وتقدّمك معك على أي جهاز';

  @override
  String get accountWelcome => 'مرحباً بك';

  @override
  String get accountSignOut => 'تسجيل الخروج';

  @override
  String get accountSignOutMessage =>
      'ستبقى بياناتك محفوظة على هذا الجهاز، ويمكنك الدخول مجدداً في أي وقت.';

  @override
  String get accountDelete => 'حذف حسابي وبياناتي';

  @override
  String get accountDeleteConfirm => 'حذف الحساب';

  @override
  String get accountDeleteMessage =>
      'سيُحذف حسابك والنسخة المحفوظة في السحابة نهائياً، وتبقى بياناتك على هذا الجهاز. لا يمكن التراجع عن هذا.';

  @override
  String get accountDeleted => 'تم حذف حسابك وبياناتك السحابية';

  @override
  String get accountDeleteFailed => 'تعذّر حذف الحساب، حاول مجدداً';

  @override
  String get accountBackup => 'النسخ الاحتياطي';

  @override
  String get accountBackupNow => 'احفظ الآن';

  @override
  String get accountAutoBackup => 'النسخ التلقائي';

  @override
  String get accountAutoBackupOn => 'عند فتح التطبيق وتركه';

  @override
  String get accountAutoBackupOff => 'متوقف، احفظ يدوياً عند الحاجة';

  @override
  String get accountSignOutHint => 'تبقى بياناتك على هذا الجهاز';

  @override
  String get accountDeleteHint => 'يحذف الحساب والنسخة السحابية نهائياً';

  @override
  String get syncSaving => 'جارٍ الحفظ…';

  @override
  String get syncFailed => 'تعذّرت المزامنة، سنحاول لاحقاً';

  @override
  String get syncNever => 'لم تُحفظ نسخة بعد';

  @override
  String syncLast(String time) {
    return 'آخر نسخة: $time';
  }

  @override
  String get syncDateFormat => 'd MMM، h:mm a';

  @override
  String get accountGoogleSignIn => 'تسجيل الدخول باستخدام Google';

  @override
  String get settingsLanguage => 'اللغة · Language';

  @override
  String get notifMorningTitle => '🌅 أذكار الصباح';

  @override
  String get notifMorningBody => 'حان وقت أذكار الصباح، ابدأ يومك بذكر الله';

  @override
  String get notifEveningTitle => '🌙 أذكار المساء';

  @override
  String get notifEveningBody => 'حان وقت أذكار المساء، اختتم يومك بذكر الله';

  @override
  String get notifKahfTitle => '📖 سورة الكهف';

  @override
  String get notifKahfBody =>
      'يوم الجمعة، لا تنسَ قراءة سورة الكهف، نورٌ ما بين الجمعتين';

  @override
  String get notifWirdTitle => '📖 الورد اليومي';

  @override
  String get notifWirdBody =>
      'تذكير بقراءة الورد اليومي من القرآن الكريم، اجعل لك نصيباً من كتاب الله';

  @override
  String notifPrayerTitle(String prayer) {
    return 'صلاة $prayer';
  }

  @override
  String notifPrayerBody(String prayer) {
    return 'حان الآن موعد صلاة $prayer';
  }

  @override
  String get notifDuroodBody => 'صلِّ على من بكى شوقاً لرؤيتك';

  @override
  String shareSignatureCustom(String app) {
    return 'ذكر مخصص عبر تطبيق $app';
  }

  @override
  String shareSignature(String app) {
    return 'تمت المشاركة بواسطة تطبيق \"$app\"';
  }

  @override
  String shareSubject(String app) {
    return 'مشاركة من $app';
  }

  @override
  String get shareError => 'حدث خطأ أثناء المشاركة';

  @override
  String cardSignatureCustom(String app) {
    return 'نص مخصص بواسطة تطبيق $app';
  }

  @override
  String cardSignature(String app) {
    return 'بواسطة تطبيق $app';
  }

  @override
  String get appNameShort => 'ذكر';

  @override
  String shareAppMessage(String url) {
    return 'حمّل تطبيق \"ذكر\" الآن، رفيقك في الأذكار والعبادات:\n$url';
  }

  @override
  String get developerName => 'م.زيد مهدي';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonNew => 'جديد';

  @override
  String get shareAsTextHint => 'نسخ النص أو مشاركته مباشرة';

  @override
  String get shareAsImageHint => 'توليد صورة احترافية';

  @override
  String get shareOptions => 'خيارات المشاركة';

  @override
  String get commonCopy => 'نسخ';

  @override
  String get commonShare => 'مشاركة';

  @override
  String get readMore => 'قراءة المزيد';

  @override
  String get readLess => ' قراءة أقل';

  @override
  String get thikrDone => 'تم بحمد الله';

  @override
  String ofTotal(Object total) {
    return 'من $total';
  }

  @override
  String get calcTitle => 'حساب المواقيت';

  @override
  String get calcMethod => 'طريقة الحساب';

  @override
  String get calcRamadanIsha => 'عشاء رمضان بعد 120 دقيقة';

  @override
  String get calcRamadanIshaHint =>
      'يكون العشاء بعد المغرب بساعتين في رمضان، كما في التقويم الرسمي';

  @override
  String get calcAsr => 'وقت العصر';

  @override
  String get calcAdjust => 'تعديل بالدقائق';

  @override
  String get calcAdjustHint =>
      'لمطابقة مسجدك: قدّم الوقت أو أخّره بدقائق قليلة.';

  @override
  String get calcHighLat => 'المناطق الشمالية';

  @override
  String get calcHighLatHint =>
      'للبلاد التي يقصر فيها الليل جداً في الصيف، فيضيع الفجر أو العشاء.';

  @override
  String get locationPermissionHint =>
      'يرجى تفعيل صلاحية الموقع من إعدادات الهاتف';

  @override
  String get athanSettings => 'إعدادات الأذان';

  @override
  String get adjustEarlier => 'أبكر بدقيقة';

  @override
  String get adjustLater => 'أخّر بدقيقة';

  @override
  String get calcCustom => 'إعدادات مخصّصة';

  @override
  String get commonReset => 'إعادة الضبط';

  @override
  String get locationUnset =>
      'موقعك غير محدد بعد، فعّل الموقع لتظهر أوقات مدينتك.';

  @override
  String get locationOffSaved =>
      'خدمة الموقع غير مفعّلة، والأوقات حسب آخر موقع محفوظ في جهازك.';

  @override
  String get locationTurnOn => 'تفعيل الموقع';

  @override
  String hijriMonthYear(String month, Object year) {
    return '$month $year هـ';
  }

  @override
  String hijriTwoMonths(String from, String to, Object year) {
    return '$from - $to $year هـ';
  }

  @override
  String hijriTwoYears(String from, Object fromYear, String to, Object toYear) {
    return '$from $fromYear - $to $toYear هـ';
  }

  @override
  String get monthPrevious => 'الشهر السابق';

  @override
  String gregorianMonthYear(String month, Object year) {
    return '$month $year م';
  }

  @override
  String get monthNext => 'الشهر التالي';

  @override
  String get backToToday => 'العودة لليوم';

  @override
  String get gregorian => 'ميلادي';

  @override
  String get hijri => 'هجري';

  @override
  String get qiblaTitle => 'اتجاه القبلة';

  @override
  String get commonRetry => 'أعد المحاولة';

  @override
  String get locationDenied => 'تم رفض إذن خدمة الموقع';

  @override
  String get locationMustEnable => 'يجب تشغيل خدمة الموقع';

  @override
  String get locationPleaseEnable => 'الرجاء تمكين خدمة الموقع';

  @override
  String get qiblaError => 'تعذّر تحديد الاتجاه، تأكد من الموقع والبوصلة';

  @override
  String get qiblaFacing => 'أنت في اتجاه القبلة';

  @override
  String get qiblaTurn => 'أدر هاتفك نحو الكعبة المشرفة';

  @override
  String qiblaFromNorth(String degrees) {
    return '$degrees° عن الشمال';
  }

  @override
  String get qiblaCalibrate =>
      'البوصلة غير دقيقة، حرّك هاتفك على شكل ٨ لمعايرتها';

  @override
  String get misbahaWriteFirst => 'اكتب الذكر أولاً';

  @override
  String misbahaLimit(int max) {
    return 'وصلت إلى الحد الأعلى ($max أذكار)، احذف ذكراً أولاً';
  }

  @override
  String get misbahaExists => 'هذا الذكر موجود بالفعل';

  @override
  String get misbahaResetTitle => 'تصفير العداد';

  @override
  String get misbahaResetMessage => 'هل تريد تصفير عدّاد هذا الذكر؟';

  @override
  String get misbahaReset => 'تصفير';

  @override
  String misbahaCompleted(String count) {
    return 'أتممت $count تسبيحة';
  }

  @override
  String get misbahaTitle => 'المسبحة الإلكترونية';

  @override
  String misbahaTarget(String count) {
    return 'الهدف $count';
  }

  @override
  String get misbahaNoTarget => 'بدون هدف';

  @override
  String get misbahaRoundTarget => 'هدف الجولة';

  @override
  String get misbahaAdd => 'إضافة ذكر';

  @override
  String get misbahaAddHint => 'مثال: اللهم صلِّ على محمد';

  @override
  String get commonAdd => 'إضافة';

  @override
  String get misbahaTasbih => 'تسبيحة';

  @override
  String get misbahaDeleteTitle => 'حذف الذكر';

  @override
  String misbahaDeleteMessage(String dhikr) {
    return 'هل تريد حذف «$dhikr» وعدّاده؟';
  }

  @override
  String get commonDelete => 'حذف';

  @override
  String get misbahaPick => 'اختر الذكر';

  @override
  String get misbahaAddCustom => 'إضافة ذكر خاص';

  @override
  String get misbahaLimitShort => 'وصلت إلى الحد الأعلى';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonCopied => 'تم النسخ';

  @override
  String get calcMethodUmmAlQura => 'أم القرى (مكة المكرمة)';

  @override
  String get calcMethodUmmAlQuraDetail =>
      'الفجر 18.5° والعشاء بعد المغرب بـ 90 دقيقة';

  @override
  String get calcMethodMuslimWorldLeague => 'رابطة العالم الإسلامي';

  @override
  String get calcMethodMuslimWorldLeagueDetail => 'الفجر 18° والعشاء 17°';

  @override
  String get calcMethodEgyptian => 'الهيئة المصرية العامة للمساحة';

  @override
  String get calcMethodEgyptianDetail => 'الفجر 19.5° والعشاء 17.5°';

  @override
  String get calcMethodKarachi => 'جامعة العلوم الإسلامية - كراتشي';

  @override
  String get calcMethodKarachiDetail => 'الفجر 18° والعشاء 18°';

  @override
  String get calcMethodNorthAmerica => 'أمريكا الشمالية (ISNA)';

  @override
  String get calcMethodNorthAmericaDetail => 'الفجر 15° والعشاء 15°';

  @override
  String get calcMethodDubai => 'دبي';

  @override
  String get calcMethodDubaiDetail => 'الفجر 18.2° والعشاء 18.2°';

  @override
  String get calcMethodKuwait => 'الكويت';

  @override
  String get calcMethodKuwaitDetail => 'الفجر 18° والعشاء 17.5°';

  @override
  String get calcMethodQatar => 'قطر';

  @override
  String get calcMethodQatarDetail =>
      'الفجر 18° والعشاء بعد المغرب بـ 90 دقيقة';

  @override
  String get calcMethodSingapore => 'سنغافورة';

  @override
  String get calcMethodSingaporeDetail => 'الفجر 20° والعشاء 18°';

  @override
  String get calcMethodTurkey => 'تركيا (رئاسة الشؤون الدينية)';

  @override
  String get calcMethodTurkeyDetail => 'الفجر 18° والعشاء 17°';

  @override
  String get calcMethodTehran => 'طهران (معهد الجيوفيزياء)';

  @override
  String get calcMethodTehranDetail => 'الفجر 17.7° والعشاء 14° والمغرب 4.5°';

  @override
  String get calcMethodMoonSighting => 'لجنة رؤية الهلال';

  @override
  String get calcMethodMoonSightingDetail => 'الفجر 18° والعشاء 18°';

  @override
  String get asrMadhabJumhur => 'الجمهور';

  @override
  String get asrMadhabJumhurDetail =>
      'الشافعي والمالكي والحنبلي: ظل الشيء مثله';

  @override
  String get asrMadhabHanafi => 'الحنفي';

  @override
  String get asrMadhabHanafiDetail => 'ظل الشيء مثليه، فيتأخر وقت العصر';

  @override
  String get highLatMiddleOfNight => 'منتصف الليل';

  @override
  String get highLatMiddleOfNightDetail =>
      'الفجر والعشاء لا يتجاوزان منتصف الليل';

  @override
  String get highLatSeventhOfNight => 'سُبع الليل';

  @override
  String get highLatSeventhOfNightDetail => 'يُحدَّد بسُبع الليل من أوله وآخره';

  @override
  String get highLatTwilightAngle => 'زاوية الشفق';

  @override
  String get highLatTwilightAngleDetail => 'نسبة الزاوية إلى 60° من الليل';

  @override
  String get beadWood => 'خشبي';

  @override
  String get beadAmber => 'كهرماني';

  @override
  String get beadEmerald => 'زمردي';

  @override
  String get beadRuby => 'ياقوتي';

  @override
  String get beadOnyx => 'عقيق أسود';

  @override
  String get beadSilver => 'فضي';

  @override
  String get ayahOfDay => 'آية اليوم';

  @override
  String get hadithOfDay => 'حديث اليوم';

  @override
  String get dhikrOfDay => 'ذكر اليوم';

  @override
  String get locationFailed =>
      'تعذّر تحديد موقعك، تأكد من تشغيل الموقع وحاول مجدداً';

  @override
  String homeRemaining(String time, String prayer) {
    return 'متبقي $time على صلاة $prayer';
  }

  @override
  String gregorianDate(int day, String month, int year) {
    return '$day $month $year م';
  }

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year هـ';
  }

  @override
  String get locationSetMine => 'تحديد موقعي';

  @override
  String get pressAgainToExit => 'اضغط مرة أخرى للخروج';

  @override
  String get fridaySunan => 'سنن يوم الجمعة';

  @override
  String get fridayLight => 'نور ما بين الجمعتين';

  @override
  String get fridayKahf => 'قراءة سورة الكهف';

  @override
  String get fridaySalawat => 'كثرة الصلاة على النبي ﷺ';

  @override
  String get fridayGhusl => 'الاغتسال والتطيب';

  @override
  String get fridayHour => 'ساعة الاستجابة';

  @override
  String get monday => 'الاثنين';

  @override
  String get thursday => 'الخميس';

  @override
  String get fastTomorrow => 'تذكير بصيام غدٍ';

  @override
  String fastDay(String day) {
    return 'صيام يوم $day';
  }

  @override
  String get fastHadith =>
      'عن النبي ﷺ قال: \"تُعْرَضُ الأعمالُ يومَ الاثنين والخميس، فَأُحِبُّ أَنْ يُعْرَضَ عَملي وأنا صائم\".';

  @override
  String get featureQuran => 'القرآن الكريم';

  @override
  String get featureAdhkar => 'الأذكار';

  @override
  String get featureHisn => 'حصن المسلم';

  @override
  String get featureNawawi => 'الأربعين النووية';

  @override
  String get featureNames => 'أسماء الله';

  @override
  String get featureQibla => 'القبلة';

  @override
  String get featureProphets => 'قصص الأنبياء';

  @override
  String get featureMisbaha => 'المسبحة الالكترونية';

  @override
  String get featureLive => 'بث مباشر';

  @override
  String get featureRadio => 'الإذاعة';

  @override
  String get featureUmrah => 'دليل المعتمر';

  @override
  String get featureCalendar => 'التقويم الإسلامي';

  @override
  String get featureTracker => 'متتبع العبادات';

  @override
  String get comingSoon => 'قريباً إن شاء الله';

  @override
  String get habitsAllDone => 'أتممتَ صلواتك، تقبّل الله';

  @override
  String get habitsLog => 'السجل';

  @override
  String xOfY(String done, String total) {
    return '$done من $total';
  }

  @override
  String sourceWithPage(String source, Object page) {
    return '$source - صفحة $page';
  }

  @override
  String get locationAllow => 'سماح للموقع';

  @override
  String get shareCardTitle => 'الدال على الخير كفاعله';

  @override
  String get shareCardHint => 'شارك التطبيق ليكون صدقة جارية لك ولنا';

  @override
  String get shareVerb => 'شارك';

  @override
  String get athanPerPrayer => 'تفعيل الأذان لكل صلاة';

  @override
  String get fajrPrayer => 'صلاة الفجر';

  @override
  String get dhuhrPrayer => 'صلاة الظهر';

  @override
  String get asrPrayer => 'صلاة العصر';

  @override
  String get maghribPrayer => 'صلاة المغرب';

  @override
  String get ishaPrayer => 'صلاة العشاء';
}
