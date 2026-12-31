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

  @override
  String get collectionKindMultiple => 'متعدد';

  @override
  String get collectionKindMultipleHint =>
      'مجموعة آيات تجمعها للتدبر أو الحفظ أو التصنيف، وتبقى كلها محفوظة.';

  @override
  String get collectionKindSingle => 'فردي';

  @override
  String get collectionKindSingleHint =>
      'موضع واحد ينتقل معك، مثل «وصلت هنا»: إضافة آية تنقل العلامة إليها.';

  @override
  String get colorBlue => 'أزرق';

  @override
  String get colorOrange => 'برتقالي';

  @override
  String get colorGrey => 'رمادي';

  @override
  String get colorRed => 'أحمر';

  @override
  String get colorGreen => 'أخضر';

  @override
  String get khatmaSplitPages => 'بالصفحات';

  @override
  String get khatmaSplitPagesHint => 'عدد متساوٍ من الصفحات كل يوم';

  @override
  String get khatmaSplitQuarters => 'على الأرباع';

  @override
  String get khatmaSplitQuartersHint => 'ينتهي الورد عند نهاية ربع الحزب';

  @override
  String get khatmaCatchUpRedistribute => 'إعادة توزيع';

  @override
  String get khatmaCatchUpRedistributeHint =>
      'يُقسَّم الباقي على الأيام المتبقية ويبقى موعد الختم';

  @override
  String get khatmaCatchUpExtend => 'تمديد';

  @override
  String get khatmaCatchUpExtendHint =>
      'يبقى الورد اليومي كما هو ويتأخر موعد الختم';

  @override
  String get mistakeHaraka => 'حركة';

  @override
  String get mistakeLetter => 'حرف';

  @override
  String get mistakeWord => 'كلمة';

  @override
  String get mistakeTajweed => 'تجويد';

  @override
  String get mistakeForgot => 'نسيان';

  @override
  String get mistakeStop => 'وقف وابتداء';

  @override
  String get readingThemeCream => 'كريمي';

  @override
  String get readingThemeGreen => 'أخضر';

  @override
  String get readingThemeSepia => 'ورقي';

  @override
  String get readingThemeDark => 'ليلي';

  @override
  String get readingThemeMidnight => 'كحلي';

  @override
  String get tasmeeModeTasmee => 'تسميع';

  @override
  String get tasmeeModeTasmeeHint => 'الكلمات مخفية وتظهر مع التلاوة';

  @override
  String get tasmeeModeCorrector => 'مصحّح';

  @override
  String get tasmeeModeCorrectorHint => 'الكلمات ظاهرة ويُنبَّه على الخطأ';

  @override
  String get tasmeeModeTeacher => 'معلّم';

  @override
  String get tasmeeModeTeacherHint => 'يتلو القارئ الآية ثم تعيدها بعده';

  @override
  String get tasmeeMistakePronunciation => 'نطق';

  @override
  String get tasmeeMistakeTashkeel => 'تشكيل';

  @override
  String get tasmeeMistakeTajweed => 'تجويد';

  @override
  String get wordInfoMeaning => 'المعنى';

  @override
  String get wordInfoTasreef => 'التصريف';

  @override
  String get wordInfoEerab => 'الإعراب';

  @override
  String get wordInfoRecitations => 'القراءات';

  @override
  String get surahSectionIntro => 'نبذة عنها';

  @override
  String get surahSectionNames => 'أسماؤها';

  @override
  String get surahSectionPurposes => 'مقاصدها';

  @override
  String get surahSectionTopics => 'موضوعاتها';

  @override
  String get surahSectionRevelation => 'أسباب نزولها';

  @override
  String get surahSectionGrace => 'فضلها';

  @override
  String get surahSectionProphet => 'من هدي النبي ﷺ فيها';

  @override
  String get reciterMurattal => 'مرتل';

  @override
  String get reciterMujawwad => 'مجود';

  @override
  String get reciterMuallim => 'المصحف المعلم';

  @override
  String get tajweedLazimShort => 'مدّ ٦';

  @override
  String get tajweedLazimTitle => 'مدّ لازم: ست حركات';

  @override
  String get tajweedLazimHint => 'حرف مدّ بعده سكون لازم.';

  @override
  String get tajweedMuttasilShort => 'مدّ ٤–٥';

  @override
  String get tajweedMuttasilTitle => 'مدّ متصل أو منفصل: أربع أو خمس حركات';

  @override
  String get tajweedMuttasilHint =>
      'حرف مدّ بعده همزة، في الكلمة نفسها (متصل) أو في أول التي تليها (منفصل).';

  @override
  String get tajweedJaizShort => 'مدّ ٢–٤–٦';

  @override
  String get tajweedJaizTitle => 'مدّ جائز: حركتان أو أربع أو ست';

  @override
  String get tajweedJaizHint =>
      'كالمدّ العارض للسكون عند الوقف على آخر الكلمة.';

  @override
  String get tajweedTwoShort => 'مدّ ٢';

  @override
  String get tajweedTwoTitle => 'مدّ حركتان';

  @override
  String get tajweedTwoHint => 'يُمدّ الحرف بمقدار حركتين.';

  @override
  String get tajweedGhunnaShort => 'غُنّة';

  @override
  String get tajweedGhunnaTitle => 'إخفاء ومواضع الغُنّة';

  @override
  String get tajweedGhunnaHint =>
      'صوت من الأنف بمقدار حركتين، كالنون والميم المشدّدتين والإخفاء.';

  @override
  String get tajweedQalqalaShort => 'قلقلة';

  @override
  String get tajweedQalqalaTitle => 'قلقلة';

  @override
  String get tajweedQalqalaHint =>
      'نبرة في الصوت عند النطق بأحد حروف «قطب جد» ساكنًا.';

  @override
  String get tajweedTafkhimShort => 'تفخيم';

  @override
  String get tajweedTafkhimTitle => 'تفخيم';

  @override
  String get tajweedTafkhimHint => 'حرف يُنطق بصوت ممتلئ مفخَّم.';

  @override
  String get tajweedSilentShort => 'لا يُلفظ';

  @override
  String get tajweedSilentTitle => 'إدغام، وما لا يُلفظ';

  @override
  String get tajweedSilentHint =>
      'حرف يُكتب ولا يُنطق، كهمزة الوصل واللام الشمسية، أو يُدغم فيما بعده.';

  @override
  String get tasmeeErrMic =>
      'اسمح للتطبيق باستخدام الميكروفون من إعدادات الجهاز ثم أعد المحاولة';

  @override
  String get tasmeeErrNoSound =>
      'لم يصل صوت من الميكروفون، تأكّد من السماح للتطبيق باستخدامه';

  @override
  String get tasmeeErrDownload =>
      'تعذّر تنزيل نموذج التسميع، تحقّق من الاتصال وحاول مجددًا';

  @override
  String get tasmeeErrInit => 'تعذّر تجهيز محرّك التسميع، حاول مجددًا';

  @override
  String get tasmeeErrEval => 'تعذّر تقييم التلاوة، أعد المحاولة';

  @override
  String get tasmeeErrRecord =>
      'تعذّر بدء التسجيل، تأكّد من إذن الميكروفون وحاول مجددًا';

  @override
  String get tasmeeErrPage => 'تعذّر تجهيز هذه الصفحة للتسميع، حاول بعد لحظات';

  @override
  String get tasmeeErrNoServer =>
      'أدخل عنوان خادم التسميع من الإعدادات قبل البدء';

  @override
  String get tasmeeErrServer =>
      'تعذّر الوصول إلى خادم التسميع، تحقّق من العنوان والاتصال';

  @override
  String get tasmeeErrGeneric => 'تعذّر إكمال التسميع، حاول مجددًا';

  @override
  String get tasmeeErrUnclear =>
      'لم نتمكّن من تمييز التلاوة، اقرأ بصوت أوضح وقرّب الهاتف منك';

  @override
  String get notifKhatmaBody => 'حان وقت وردك اليوم من القرآن الكريم';

  @override
  String get qCouldNotPlayTheRecitation =>
      'تعذّر تشغيل التلاوة، تحقّق من الاتصال بالإنترنت';

  @override
  String get qLastRead => 'آخر قراءة';

  @override
  String get qKhatma => 'ختمة';

  @override
  String get qHorizontal => 'أفقي';

  @override
  String get qGoToVerse => 'انتقل إلى آية';

  @override
  String get qListen => 'الاستماع';

  @override
  String get qPlay => 'تشغيل';

  @override
  String get qRepeatEachVerse => 'تكرار كل آية';

  @override
  String get qOnce => 'مرة';

  @override
  String get qRepeatThePassage => 'تكرار المقطع';

  @override
  String get qNonStop => 'بلا توقف';

  @override
  String get qRepeatThePassageNonStop => 'تكرار المقطع بلا توقف';

  @override
  String get qSpeed => 'السرعة';

  @override
  String get qChange => 'تغيير';

  @override
  String get qSearchASurahByName => 'ابحث عن سورة بالاسم أو الرقم';

  @override
  String get qDownloadRecitations => 'تحميل التلاوات';

  @override
  String get qToListenOffline => 'للاستماع دون إنترنت';

  @override
  String get qDownload => 'تحميل';

  @override
  String get qFromSurah => 'من سورة';

  @override
  String get qToSurah => 'إلى سورة';

  @override
  String get qReciter => 'القارئ';

  @override
  String get qTheDownloadStoppedCheckYour =>
      'توقف التحميل، تحقّق من الاتصال ثم أعد المحاولة. ما حُمّل محفوظ.';

  @override
  String get qNoDownloadedRecitationsYet => 'لا توجد تلاوات محمّلة بعد';

  @override
  String get qDeleteAllDownloadedRecitations => 'حذف كل التلاوات المحمّلة؟';

  @override
  String get qYouWillNeedTheInternet =>
      'ستحتاج إلى الإنترنت للاستماع إليها مجددًا.';

  @override
  String get qDeleteAll => 'حذف الكل';

  @override
  String get qDeleteThisReciterSRecitations => 'حذف تلاوات هذا القارئ';

  @override
  String get qChooseVerse => 'اختيار الآية';

  @override
  String get qPreviousVerse => 'الآية السابقة';

  @override
  String get qPause => 'إيقاف مؤقت';

  @override
  String get qNextVerse => 'الآية التالية';

  @override
  String get qEnd => 'إنهاء';

  @override
  String get qRecitationFinished => 'انتهت التلاوة';

  @override
  String get qOneVerse => 'آية واحدة';

  @override
  String get qGoToVerse2 => 'الانتقال إلى آية';

  @override
  String get qFavourites => 'المفضّلون';

  @override
  String get qAllReciters => 'كل القرّاء';

  @override
  String get qStopSample => 'إيقاف العينة';

  @override
  String get qListenToASample => 'استمع لعينة';

  @override
  String get qRemoveFromFavourites => 'إزالة من المفضّلين';

  @override
  String get qAddToFavourites => 'إضافة إلى المفضّلين';

  @override
  String get qChooseTheSurah => 'اختر السورة';

  @override
  String get qPassage => 'المقطع';

  @override
  String get qBack5Seconds => 'رجوع ٥ ثوانٍ';

  @override
  String get qForward5Seconds => 'تقديم ٥ ثوانٍ';

  @override
  String get qVersesCopied => 'تم نسخ الآيات';

  @override
  String get qVerseCopied => 'تم نسخ الآية';

  @override
  String get qNote => 'ملاحظة';

  @override
  String get qTafsir => 'التفسير';

  @override
  String get qVerses => 'الآيات';

  @override
  String get qVerse => 'الآية';

  @override
  String get qContinue => 'استمرار';

  @override
  String get qFromTo => 'من… إلى';

  @override
  String get qTapAnyWordInThe =>
      'اضغط على أي كلمة في الآية لترى معناها وتسمع نطقها';

  @override
  String get qPreviousWord => 'الكلمة السابقة';

  @override
  String get qNextWord => 'الكلمة التالية';

  @override
  String get qEditTheMistakeMark => 'تعديل علامة الخطأ';

  @override
  String get qMarkAMistakeInThis => 'علّم خطأً في هذه الكلمة';

  @override
  String get qListen2 => 'استمع';

  @override
  String get qCouldNotShowThisInformation => 'تعذّر عرض المعلومة';

  @override
  String get commonResume => 'متابعة';

  @override
  String get qStopScrolling => 'إيقاف التمرير';

  @override
  String get qRecite => 'التسميع';

  @override
  String get qMushafView => 'عرض المصحف';

  @override
  String get qVersesWithTafsir => 'الآيات مع التفسير';

  @override
  String get qAutoScroll => 'تمرير تلقائي';

  @override
  String get qReadingSettings => 'إعدادات القراءة';

  @override
  String get qRecitationMode => 'وضع التسميع';

  @override
  String get qBack => 'رجوع';

  @override
  String get qIndex => 'الفهرس';

  @override
  String get qSearch => 'بحث';

  @override
  String get qBookmarks => 'العلامات';

  @override
  String get qYourCollectionsAndNotes => 'تصنيفاتك وملاحظاتك';

  @override
  String get qNewCollection => 'تصنيف جديد';

  @override
  String get qKhatmas => 'الختمات';

  @override
  String get qStartAKhatma => 'ابدأ ختمة';

  @override
  String get qNotes => 'الملاحظات';

  @override
  String get qNoNotes => 'لا ملاحظات';

  @override
  String get qMistakes => 'الأخطاء';

  @override
  String get qNoMistakes => 'لا أخطاء';

  @override
  String get qCollectYourVerses => 'صنّف آياتك';

  @override
  String get qCreateACollection => 'إنشاء تصنيف';

  @override
  String get qToday => 'اليوم';

  @override
  String get qYesterday => 'أمس';

  @override
  String get qNoVerses => 'لا آيات';

  @override
  String get qTwoVerses => 'آيتان';

  @override
  String get qManyVerses => 'آيات كثيرة';

  @override
  String get qOnePlace => 'موضع واحد';

  @override
  String get qAVerseWasRemoved => 'حُذفت آية';

  @override
  String get qTheCollectionIsEmptyAnd => 'التصنيف فارغ، وسيُحذف.';

  @override
  String get qSingleOnePlace => 'فردي · موضع واحد';

  @override
  String get qEditCollection => 'تعديل التصنيف';

  @override
  String get qDeleteCollection => 'حذف التصنيف';

  @override
  String get qClearAll => 'إلغاء الكل';

  @override
  String get qSelectAll => 'تحديد الكل';

  @override
  String get qDate => 'التاريخ';

  @override
  String get qMushafOrder => 'المصحف';

  @override
  String get qSelect => 'تحديد';

  @override
  String get qASingleMarkItMoves =>
      'علامة فردية: تنتقل إلى أي آية تضيفها إليها، فتبقى دائماً حيث وصلت.';

  @override
  String get qYouHaveNotPlacedThe => 'لم تضع العلامة بعد';

  @override
  String get qYouAreNowAt => 'أنت الآن في';

  @override
  String get qYourPlaces => 'مواضعك';

  @override
  String get qReflection => 'تدبر';

  @override
  String get collectionPresetMemorise => 'حفظ';

  @override
  String get qReview => 'مراجعة';

  @override
  String get qDuas => 'أدعية';

  @override
  String get qIReachedHere => 'وصلت هنا';

  @override
  String get qTodaySPortion => 'ورد اليوم';

  @override
  String get qKhatma2 => 'الختمة';

  @override
  String get qWriteANameForThe => 'اكتب اسماً للتصنيف';

  @override
  String get qYouAlreadyHaveACollection => 'لديك تصنيف بهذا الاسم';

  @override
  String get qCollectionName => 'اسم التصنيف';

  @override
  String get qType => 'النوع';

  @override
  String get qColour => 'اللون';

  @override
  String get qEGReflectionMemorising => 'مثل: تدبر، حفظ...';

  @override
  String get qOk => 'موافق';

  @override
  String get qNoNotesYet => 'لا ملاحظات بعد';

  @override
  String get qLongPressAVerseThen =>
      'اضغط مطوّلاً على آية، ثم «ملاحظة» لتكتب تدبّرك أو فائدة تعود إليها.';

  @override
  String get qNoteDeleted => 'حُذفت الملاحظة';

  @override
  String get qEditNote => 'تعديل الملاحظة';

  @override
  String get qDiscardChanges => 'تجاهل التعديلات؟';

  @override
  String get qTheNoteIsNotSaved => 'لم تُحفظ الملاحظة بعد.';

  @override
  String get qDiscard => 'تجاهل';

  @override
  String get qDeleteTheNote => 'حذف الملاحظة؟';

  @override
  String get qDeleteNote => 'حذف الملاحظة';

  @override
  String get qSave => 'حفظ';

  @override
  String get qWriteYourReflectionOrA => 'اكتب تدبّرك أو فائدة عن هذه الآية...';

  @override
  String get qUndo => 'تراجع';

  @override
  String get qHide => 'إخفاء';

  @override
  String get qVerseNumberOrAWord => 'رقم الآية أو كلمة منها';

  @override
  String get qCouldNotLoadTheVerses => 'تعذّر تحميل الآيات';

  @override
  String get qNoVerseWithThisNumber => 'لا توجد آية بهذا الرقم أو النص';

  @override
  String get qSurahs => 'السور';

  @override
  String get qJuz => 'الأجزاء';

  @override
  String get qHideQuarters => 'إخفاء الأرباع';

  @override
  String get qShowQuarters => 'عرض الأرباع';

  @override
  String get qChooseAVerse => 'اختر آية';

  @override
  String get qCloseTheVerseList => 'إغلاق قائمة الآيات';

  @override
  String get qClear => 'مسح';

  @override
  String get qLoadingTheIndex => 'جارٍ تحميل الفهرس…';

  @override
  String get qNoSurahWithThisName => 'لا توجد سورة بهذا الاسم';

  @override
  String get qTryPartOfTheName =>
      'جرّب جزءاً من الاسم مثل «بقرة» أو رقم السورة مثل ١٨';

  @override
  String get qMeccan => 'مكية';

  @override
  String get qMedinan => 'مدنية';

  @override
  String get qTodaySPortionDone => 'أتممت ورد اليوم';

  @override
  String get qContinueReading => 'تابع القراءة';

  @override
  String get qStartReading => 'ابدأ القراءة';

  @override
  String get qKhatmaName => 'اسم الختمة';

  @override
  String get qRename => 'تعديل الاسم';

  @override
  String get qProgress => 'التقدّم';

  @override
  String get qDaysInARow => 'أيام متتالية';

  @override
  String get qDays => 'الأيام';

  @override
  String get qIfYouMissADay => 'إذا فاتك يوم';

  @override
  String get qContinuousKhatma => 'ختمة مستمرة';

  @override
  String get qWhenItIsDoneA =>
      'عند إتمامها تبدأ ختمة جديدة بنفس الإعدادات تلقائيًا';

  @override
  String get qNoReminder => 'بدون تذكير';

  @override
  String get qYourProgressInThisKhatma => 'يُحذف تقدّمك في هذه الختمة.';

  @override
  String get qDeleteKhatma => 'حذف الختمة';

  @override
  String get qComplete => 'مكتمل';

  @override
  String get qPartial => 'جزئي';

  @override
  String get qMissed => 'فائت';

  @override
  String get khatmaDayToday => 'اليوم';

  @override
  String get qDuaForCompletingTheQuran => 'دعاء ختم القران';

  @override
  String get qDuaForCompletingTheQuran2 => 'دعاء ختم القرآن';

  @override
  String get qStartANewKhatma => 'ابدأ ختمة جديدة';

  @override
  String get qLessThanHalfAJuz => 'أقل من نصف جزء يوميًا';

  @override
  String get qAboutHalfAJuzA => 'حوالي نصف جزء يوميًا';

  @override
  String get qAboutOneJuzADay => 'حوالي جزء يوميًا';

  @override
  String get qAboutOneAndAHalf => 'حوالي جزء ونصف يوميًا';

  @override
  String get qCompleteTheQuranWithA => 'اختم القرآن بخطة تناسبك';

  @override
  String get qNewKhatma => 'ختمة جديدة';

  @override
  String get qKhatmasYouCompleted => 'ختمات أتممتها';

  @override
  String get qStartTheKhatma => 'ابدأ الختمة';

  @override
  String get qKhatmaNameEGRamadan => 'اسم الختمة (مثل: ختمة رمضان)';

  @override
  String get qDuration => 'المدة';

  @override
  String get qOtherDuration => 'مدة أخرى';

  @override
  String get qNumberOfDays => 'عدد الأيام';

  @override
  String get qStart => 'البداية';

  @override
  String get qFromAlFatiha => 'من الفاتحة';

  @override
  String get qPortionSplit => 'تقسيم الورد';

  @override
  String get qTafsirUnderTheVerses => 'التفسير تحت الآيات';

  @override
  String get qNoTafsir => 'بدون تفسير';

  @override
  String get qOtherTafsirsFromTheLibrary => 'تفاسير أخرى من المكتبة';

  @override
  String get qNote2 => 'الملاحظة';

  @override
  String get qListenFromThisVerse => 'استماع من هذه الآية';

  @override
  String get qVerseOptions => 'خيارات الآية';

  @override
  String get qShowLess => 'عرض أقل';

  @override
  String get qMore => 'المزيد';

  @override
  String get qNoMarkedMistakes => 'لا أخطاء معلّمة';

  @override
  String get qLongPressAVerseThen2 =>
      'اضغط مطوّلاً على آية، ثم القلم بجانب الكلمة لتعلّم خطأً فيها.';

  @override
  String get qShowThemOnThePages => 'إظهارها في الصفحات';

  @override
  String get qTheVerseSMarksWere => 'مُسحت علامات الآية';

  @override
  String get qMistakeMark => 'علامة خطأ';

  @override
  String get qEditTheMark => 'تعديل العلامة';

  @override
  String get qPlaceTheMark => 'ضع العلامة';

  @override
  String get qClearIt => 'امسحها';

  @override
  String get qMistakeType => 'نوع الخطأ';

  @override
  String get qTimes => 'عدد المرات';

  @override
  String get qNoteOptional => 'ملاحظة (اختياري)';

  @override
  String get qTheLastReadMarkWas => 'أُزيلت علامة آخر قراءة';

  @override
  String get qTheLastReadMarkWas2 => 'وُضعت علامة آخر قراءة على هذه الصفحة';

  @override
  String get qRemoveTheLastReadMark => 'إزالة علامة آخر قراءة';

  @override
  String get qPlaceTheLastReadMark => 'وضع علامة آخر قراءة';

  @override
  String get qSurahInformation => 'معلومات السورة';

  @override
  String get qFromVerse => 'من آية';

  @override
  String get qToVerse => 'إلى آية';

  @override
  String get qPage => 'الصفحة';

  @override
  String get qSurah => 'السورة';

  @override
  String get qFrom => 'من';

  @override
  String get qTo => 'إلى';

  @override
  String get qRecentSearches => 'عمليات البحث الأخيرة';

  @override
  String get qSearchForAVerseOr => 'ابحث عن آية أو سورة';

  @override
  String get qSearchTheHolyQuran => 'ابحث في القرآن الكريم';

  @override
  String get qKeepTyping => 'أكمل الكتابة';

  @override
  String get qTypeAtLeastTwoLetters => 'اكتب حرفين على الأقل للبحث في الآيات.';

  @override
  String get qCheckTheWordOrTry => 'تأكد من الكلمة، أو جرّب جزءاً منها.';

  @override
  String get qTurnOffExactMatch => 'إيقاف البحث المطابق';

  @override
  String get qOccurrences => 'تكرار الكلمة';

  @override
  String get qExactMatch => 'بحث مطابق';

  @override
  String get qAppearance => 'المظهر';

  @override
  String get qReading => 'القراءة';

  @override
  String get qTajweedColours => 'تلوين التجويد';

  @override
  String get qColourTheLettersByThe => 'تلوين الحروف حسب أحكام التجويد';

  @override
  String get qTajweedColoursGuide => 'ألوان التجويد';

  @override
  String get qLearnWhatEachColourMeans => 'تعرّف على معنى كل لون';

  @override
  String get qPageTurning => 'تقليب الصفحات';

  @override
  String get qKeepTheScreenOn => 'إبقاء الشاشة مضاءة';

  @override
  String get qTheScreenStaysOnWhile => 'لا تنطفئ الشاشة أثناء القراءة';

  @override
  String get qRecitations => 'التلاوات';

  @override
  String get qRestoreTheDefaultSettings => 'استعادة الإعدادات الافتراضية؟';

  @override
  String get qRestore => 'استعادة';

  @override
  String get qRestoreDefaultSettings => 'استعادة الإعدادات الافتراضية';

  @override
  String get qChooseAColourToSee => 'اختر لونًا لترى مثاله من المصحف';

  @override
  String get qTheColoursHelpWithReading =>
      'الألوان تُعين على القراءة، وإتقان الأحكام بالتلقّي على معلّم.';

  @override
  String get shareContinued => 'تابع';

  @override
  String get qCouldNotCreateTheImage => 'تعذّر إنشاء الصورة';

  @override
  String get qNone => 'بدون';

  @override
  String get qInTheOrderYouChoose => 'بالترتيب الذي تختاره';

  @override
  String get qDownloadATafsirFromThe =>
      'حمّل تفسيراً من مكتبة التفاسير ليظهر هنا';

  @override
  String get qOptions => 'الخيارات';

  @override
  String get qAppSignature => 'توقيع التطبيق';

  @override
  String get qImage => 'صورة';

  @override
  String get qText => 'نص';

  @override
  String get qRevelation => 'نزولها';

  @override
  String get qVerses2 => 'آياتها';

  @override
  String get qOrder => 'ترتيبها';

  @override
  String get qJuz2 => 'الجزء';

  @override
  String get qRead => 'اقرأ';

  @override
  String get qAboutTheSurah => 'عن السورة';

  @override
  String get qTafsirLibrary => 'مكتبة التفاسير';

  @override
  String get qTafsirCopied => 'تم نسخ التفسير';

  @override
  String get qCouldNotReadThisTafsir => 'تعذّر قراءة هذا التفسير';

  @override
  String get qNoUnusualWordsThatNeed =>
      'لا كلمات غريبة تحتاج بياناً في هذه الآية';

  @override
  String get qAlWahidiMentionsNoReason => 'لا يذكر الواحدي سبب نزول لهذه الآية';

  @override
  String get qThisBookHasNoTafsir => 'لا يوجد تفسير لهذه الآية في هذا الكتاب';

  @override
  String get qHideTheChains => 'إخفاء الأسانيد';

  @override
  String get qShowTheChains => 'إظهار الأسانيد';

  @override
  String get qAlWahidiSNarrationsWith =>
      'روايات الواحدي بأسانيدها، وفيها الصحيح وغيره.';

  @override
  String get qQuranText => 'نص القرآن';

  @override
  String get qTafsirText => 'نص التفسير';

  @override
  String get qShownBooksAppearUnderEach =>
      'المعروضة تظهر تحت كل آية بهذا الترتيب، اسحب من المقبض لتغييره';

  @override
  String get qHidden => 'مخفية';

  @override
  String get qAllTafsirsAreDownloadedOn => 'كل التفاسير محمّلة على جهازك';

  @override
  String get qDownloadFailedCheckYourConnection =>
      'تعذّر التحميل، تحقّق من الاتصال';

  @override
  String get qShow => 'إظهار';

  @override
  String get qListenToTheVerse => 'استمع إلى الآية';

  @override
  String get qBackToTheMushaf => 'رجوع إلى المصحف';

  @override
  String get qAccuracy => 'الدقة';

  @override
  String get qHideWords => 'إخفاء الكلمات';

  @override
  String get qShowWords => 'إظهار الكلمات';

  @override
  String get qStartOver => 'إعادة من البداية';

  @override
  String get qRecitationSettings => 'إعدادات التسميع';

  @override
  String get qDownloadTheRecitationModelTo => 'نزّل نموذج التسميع للبدء';

  @override
  String get qPreparingTheMicrophone => 'جارٍ تجهيز الميكروفون…';

  @override
  String get qChecking => 'جارٍ التقييم…';

  @override
  String get qYouFinishedThePageMay => 'أتممت الصفحة، بارك الله فيك';

  @override
  String get qTapSoTheReciterReads => 'اضغط ليتلو القارئ ثم أعد بعده';

  @override
  String get qTapToStartThenRecite => 'اضغط للبدء ثم اقرأ من حفظك';

  @override
  String get qPreparingTheEngine => 'جارٍ تجهيز المحرّك…';

  @override
  String get qRecordingTapToStopWhen =>
      'جارٍ التسجيل، اضغط للإيقاف عند الانتهاء';

  @override
  String get qStartRecitingFromAnyVerse => 'ابدأ التلاوة من أي آية في الصفحة';

  @override
  String get qListening => 'جارٍ الاستماع…';

  @override
  String get qCorrectTheWordThenContinue => 'صحّح الكلمة ثم تابع';

  @override
  String get qPaused => 'متوقف مؤقتًا';

  @override
  String get qTheRecitationWasNotRecognised =>
      'لم تُميَّز التلاوة · اضغط للتفاصيل';

  @override
  String get qRecitationComplete => 'اكتمل التسميع';

  @override
  String get qSomethingIsMissingInThe => 'نقصٌ في الكلمة';

  @override
  String get qSomethingExtraInTheWord => 'زيادة في الكلمة';

  @override
  String get qListening2 => 'أستمع…';

  @override
  String get qRepeatTheWord => 'إعادة الكلمة';

  @override
  String get qAccept => 'قبول';

  @override
  String get qSkip => 'تخطٍّ';

  @override
  String get qTapRepeatTheWordThen => 'اضغط «إعادة الكلمة» ثم انطقها صحيحة';

  @override
  String get qSayTheWordNow => 'انطق الكلمة الآن…';

  @override
  String get qWellDoneSaidCorrectly => 'أحسنت، نطقٌ صحيح';

  @override
  String get qStillNotRightTryAgain => 'ما زال فيها خطأ، حاول مرة أخرى';

  @override
  String get qDownloadingTheModel => 'جارٍ تنزيل النموذج…';

  @override
  String get qYouCanCloseThisThe => 'يمكنك إغلاق هذه النافذة، يستمر التنزيل';

  @override
  String get qTheModelIsReady => 'النموذج جاهز';

  @override
  String get qDeleteTheRecitationModel => 'حذف نموذج التسميع؟';

  @override
  String get qDownloadTheModel => 'تنزيل النموذج';

  @override
  String get qRecitationMode2 => 'نمط التسميع';

  @override
  String get qTheRecitationStartsOverWhen => 'يبدأ التسميع من جديد عند التغيير';

  @override
  String get qStartReciting => 'ابدأ التسميع';

  @override
  String get qPleaseWait => 'انتظر قليلًا';

  @override
  String get qDownloadTheRecitationModel => 'تنزيل نموذج التسميع';

  @override
  String get qDownloading => 'جارٍ التنزيل';

  @override
  String get qRecitationResult => 'نتيجة التسميع';

  @override
  String get tasmeeAgain => 'إعادة';

  @override
  String get qNextPage => 'الصفحة التالية';

  @override
  String get qMistakes2 => 'مواضع الخطأ';

  @override
  String get qAutomaticCorrectionCanBeWrong =>
      'التصحيح الآلي قد يخطئ ولا يغني عن معلّم مُجاز.';

  @override
  String get qMashaAllahPerfectlyMemorised => 'ما شاء الله، حفظٌ متقن';

  @override
  String get qWellDoneAFewMistakes => 'أحسنت، أخطاء قليلة';

  @override
  String get qGoodReviewTheMarkedPlaces => 'جيد، راجع المواضع المعلَّمة';

  @override
  String get qThePageNeedsReview => 'تحتاج الصفحة إلى مراجعة';

  @override
  String get qCorrectWords => 'كلمات صحيحة';

  @override
  String get qWordsWithMistakes => 'كلمات فيها خطأ';

  @override
  String get qWellDoneNoMistakesIn => 'أحسنت! لا أخطاء في هذه التلاوة';

  @override
  String get qWeCouldNotCheckThe => 'لم نتمكّن من تقييم التلاوة';

  @override
  String get qInThisModeWordsDo =>
      'لا تظهر الكلمات أثناء التلاوة في هذا الوضع، وتظهر النتيجة بعد الإيقاف.';

  @override
  String get qServerAddress => 'عنوان الخادم';

  @override
  String get qTestConnection => 'فحص الاتصال';

  @override
  String get qConnectedToTheServer => 'تم الاتصال بالخادم';

  @override
  String get qCouldNotConnectCheckThe => 'تعذّر الاتصال، تحقّق من العنوان';

  @override
  String get qMode => 'النمط';

  @override
  String get qShowAllThePageS => 'عرض كلمات الصفحة كلها للمراجعة قبل التسميع';

  @override
  String get qWordsAreAlwaysShownIn => 'الكلمات ظاهرة دائمًا في هذا النمط';

  @override
  String get qEngine => 'المحرّك';

  @override
  String get qOnThePhone => 'على الجهاز';

  @override
  String get qWorksOfflineAndMarksWords =>
      'يعمل دون إنترنت ويعلّم الكلمات مع التلاوة';

  @override
  String get qServer => 'خادم';

  @override
  String get qChecksTheRecitationAfterYou =>
      'يقيّم التلاوة بعد الإيقاف، ويحتاج عنوان خادم';

  @override
  String get qAutomaticCorrectionCanBeWrong2 =>
      'التصحيح الآلي قد يخطئ ولا يغني عن معلّم مُجاز، ودقّته أقل مع الأطفال دون 12 عامًا.';

  @override
  String get pageFlowVertical => 'عمودي';

  @override
  String surahTitle(Object name) {
    return 'سورة $name';
  }

  @override
  String surahAyah(Object surah, Object ayah) {
    return 'سورة $surah · آية $ayah';
  }

  @override
  String tafsirSpan(Object from, Object to) {
    return 'تفسير الآيات $from–$to معًا';
  }

  @override
  String wirdDoneFrom(Object name) {
    return 'أتممت ورد اليوم من «$name»';
  }

  @override
  String verseJuzPage(Object ayah, Object juz, Object page) {
    return 'الآية $ayah · $juz · صفحة $page';
  }

  @override
  String timesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرة',
      few: '$count مرات',
      two: 'مرتان',
      one: 'مرة',
    );
    return '$_temp0';
  }

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آية',
      few: '$count آيات',
      two: 'آيتان',
      one: 'آية واحدة',
      zero: 'لا آيات',
    );
    return '$_temp0';
  }

  @override
  String pagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحة',
      few: '$count صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String surahsDownloaded(int count) {
    return '$count سورة محمّلة';
  }

  @override
  String downloadedTab(Object count) {
    return 'المحمّلة ($count)';
  }

  @override
  String downloadVersesHint(Object count) {
    return '$count آية · تُحفظ على جهازك وتعمل دون إنترنت';
  }

  @override
  String downloadingSurah(Object name) {
    return 'جارٍ تحميل سورة $name';
  }

  @override
  String downloadContinues(Object reciter) {
    return '$reciter · يستمر التحميل وأنت تقرأ';
  }

  @override
  String allCount(Object count) {
    return 'الكل ($count)';
  }

  @override
  String deleteReciterDownloads(Object reciter) {
    return 'حذف كل تلاوات $reciter المحمّلة؟';
  }

  @override
  String numberedSurah(Object number, Object name) {
    return '$number. سورة $name';
  }

  @override
  String deleteSurahQ(Object name) {
    return 'حذف سورة $name؟';
  }

  @override
  String byReciter(Object reciter) {
    return 'بصوت $reciter.';
  }

  @override
  String downloadingPercent(Object percent) {
    return 'جارٍ التحميل · $percent%';
  }

  @override
  String fromTo(Object from, Object to) {
    return 'من $from إلى $to';
  }

  @override
  String rangeTitle(Object surah, Object from, Object to) {
    return '$surah · من آية $from إلى $to';
  }

  @override
  String surahVerse(Object surah, Object ayah) {
    return '$surah · آية $ayah';
  }

  @override
  String wordNumber(Object n) {
    return 'الكلمة $n';
  }

  @override
  String wordOf(Object n, Object total) {
    return 'الكلمة $n من $total';
  }

  @override
  String wordInfoNeedsDownload(Object kind) {
    return '$kind يحتاج تحميلاً واحداً، ثم يعمل دون إنترنت.';
  }

  @override
  String wordInfoNone(Object kind) {
    return 'لا توجد معلومة لهذه الكلمة في $kind';
  }

  @override
  String surahPageJuz(Object surah, Object page, Object juz) {
    return '$surah · صفحة $page · الجزء $juz';
  }

  @override
  String surahJuz(Object surah, Object juz) {
    return 'سورة $surah · الجزء $juz';
  }

  @override
  String pageJuz(Object page, Object juz) {
    return 'صفحة $page · الجزء $juz';
  }

  @override
  String pageNumber(Object page) {
    return 'الصفحة $page';
  }

  @override
  String pageShort(Object page) {
    return 'ص $page';
  }

  @override
  String get collectionsEmptyHint =>
      'اجمع آيات للتدبر أو الحفظ، أو ضع علامة «وصلت هنا» تنتقل معك. كل تصنيف يلوّن آياته في الصفحة.';

  @override
  String removedVerses(Object count) {
    return 'حُذفت $count';
  }

  @override
  String fromCollection(Object what, Object name) {
    return '$what من «$name»';
  }

  @override
  String deleteNamedQ(Object name) {
    return 'حذف «$name»؟';
  }

  @override
  String collectionDeleteMessage(Object count) {
    return 'يضم التصنيف $count، وستُحذف معه وتزول ألوانها من الصفحات.';
  }

  @override
  String collectionDeleted(Object name) {
    return 'حُذف التصنيف «$name»';
  }

  @override
  String multipleWithCount(Object count) {
    return 'متعدد · $count';
  }

  @override
  String deleteCount(Object count) {
    return 'حذف ($count)';
  }

  @override
  String noVersesIn(Object name) {
    return 'لا آيات في «$name» بعد';
  }

  @override
  String longPressThenChoose(Object name) {
    return 'اضغط مطوّلاً على آية في الصفحة، ثم اختر «$name».';
  }

  @override
  String get lastReadHint =>
      'اضغط مطوّلًا على الآية التي وصلت إليها، واختر «آخر قراءة» لتعود إليها من هنا.';

  @override
  String kindLocked(Object description) {
    return '$description\nلا يمكن تغيير النوع لأن التصنيف يضم أكثر من آية.';
  }

  @override
  String surahMeta(Object count, Object page) {
    return 'الآيات $count  ·  الصفحة $page';
  }

  @override
  String khatmaRound(Object name, Object round) {
    return '$name · الختمة $round';
  }

  @override
  String khatmaProgress(Object read, Object total, Object end) {
    return '$read من $total · الختم $end';
  }

  @override
  String todayPages(Object read, Object total) {
    return '$read/$total ص';
  }

  @override
  String readUntilPage(Object page) {
    return 'قرأت حتى ص $page';
  }

  @override
  String khatmaFinishedOn(Object date) {
    return 'ختمت بحمد الله يوم $date';
  }

  @override
  String khatmaStartedEnds(Object start, Object end) {
    return 'بدأت $start · الختم $end';
  }

  @override
  String ofPages(Object total) {
    return 'من $total صفحة';
  }

  @override
  String reminderAt(Object time) {
    return 'الساعة $time · اضغط للتغيير';
  }

  @override
  String khatmaDoneTitle(Object name) {
    return 'ختمت «$name»';
  }

  @override
  String khatmaAcceptedIn(Object days) {
    return 'تقبّل الله منك، في $days';
  }

  @override
  String khatmaNextStarted(Object round) {
    return 'بدأت «الختمة $round» تلقائيًا بنفس الإعدادات، وورد اليوم جاهز في «الختمات».';
  }

  @override
  String pagesRange(Object from, Object to) {
    return 'الصفحات $from–$to';
  }

  @override
  String aboutJuzDaily(Object count) {
    return 'حوالي $count أجزاء يوميًا';
  }

  @override
  String get khatmaPanelHint =>
      'اختر المدة، ويُقسَّم لك المصحف وردًا يوميًا، ويُحسب ما تقرؤه تلقائيًا.';

  @override
  String finishedOn(Object date) {
    return 'ختمت $date';
  }

  @override
  String khatmaPlanSummary(Object pages, Object juz, Object date) {
    return '$pages يوميًا ($juz)، وتختم بإذن الله يوم $date';
  }

  @override
  String fromPage(Object page) {
    return 'من الصفحة $page';
  }

  @override
  String surahAyahPage(Object surah, Object ayah, Object page) {
    return 'سورة $surah · آية $ayah · ص $page';
  }

  @override
  String wordSurahAyah(Object word, Object surah, Object ayah) {
    return 'الكلمة $word · سورة $surah · آية $ayah';
  }

  @override
  String ayahNumber(Object n) {
    return 'آية $n';
  }

  @override
  String goToVerse(Object title, Object ayah) {
    return 'انتقل إلى $title · الآية $ayah';
  }

  @override
  String get searchIntro =>
      'اكتب كلمة من آية أو اسم سورة، ولا حاجة للتشكيل أو الهمزات.\nوللانتقال مباشرة اكتب «٢:٢٥٥» أو «البقرة ٢٥٥».';

  @override
  String noResultsFor(Object query) {
    return 'لا نتائج لـ «$query»';
  }

  @override
  String get wholeWordHint =>
      'البحث المطابق يطلب الكلمة كاملة. جرّب إيقافه للعثور على الكلمة داخل كلمات أخرى.';

  @override
  String get restoreReadingMessage =>
      'تعود الألوان والتجويد وحجم الخط وتقليب الصفحات كما كانت أول مرة. علاماتك وملاحظاتك وختماتك لا تتغير.';

  @override
  String tafsirContinues(Object ref) {
    return 'تابع التفسير · $ref';
  }

  @override
  String verseN(Object n) {
    return 'الآية $n';
  }

  @override
  String shareMaxVerses(Object max) {
    return 'الحد الأقصى $max آية في المشاركة';
  }

  @override
  String shareNImages(Object n) {
    return 'مشاركة $n صور';
  }

  @override
  String descentOrder(Object n) {
    return 'ترتيب نزولها $n';
  }

  @override
  String surahWords(Object n) {
    return 'كلماتها $n';
  }

  @override
  String sourceLabel(Object source) {
    return 'المصدر: $source';
  }

  @override
  String myBooks(Object n) {
    return 'كتبي ($n)';
  }

  @override
  String downloadTab(Object n) {
    return 'تحميل ($n)';
  }

  @override
  String tafsirAdded(Object name) {
    return 'تم تحميل $name وإضافته';
  }

  @override
  String tasmeeWords(Object done, Object total) {
    return 'الكلمات $done / $total';
  }

  @override
  String tasmeeDownloadingModel(Object percent) {
    return 'جارٍ تنزيل النموذج $percent';
  }

  @override
  String tasmeeModelOnce(Object size) {
    return 'مرة واحدة · نحو $size ميغابايت · يعمل دون إنترنت';
  }

  @override
  String tasmeeVerseOf(Object verse, Object total) {
    return 'الآية $verse / $total';
  }

  @override
  String teacherListenAgain(Object verse) {
    return 'استمع مجددًا، يتلو القارئ الآية $verse';
  }

  @override
  String teacherReading(Object verse, Object total) {
    return 'يتلو القارئ الآية $verse من $total';
  }

  @override
  String yourTurnStop(Object verse) {
    return 'دورك الآن، اتلُ الآية $verse ثم اضغط للإيقاف';
  }

  @override
  String yourTurn(Object verse) {
    return 'دورك الآن، اتلُ الآية $verse';
  }

  @override
  String pageDoneAccuracy(Object acc) {
    return 'أتممت الصفحة · الدقة $acc';
  }

  @override
  String continueFromVerse(Object verse) {
    return 'اضغط للمتابعة من الآية $verse';
  }

  @override
  String recitationDoneAccuracy(Object acc) {
    return 'اكتمل التسميع · الدقة $acc';
  }

  @override
  String mistakeIn(Object kind) {
    return 'خطأ في $kind';
  }

  @override
  String expectedText(Object text) {
    return 'المتوقَّع: $text';
  }

  @override
  String spokenText(Object text) {
    return 'المنطوق: $text';
  }

  @override
  String stillMistakeIn(Object kind) {
    return 'ما زال فيها خطأ في $kind';
  }

  @override
  String modelOffline(Object size) {
    return 'التسميع يعمل دون إنترنت · نحو $size ميغابايت';
  }

  @override
  String modelFrees(Object size) {
    return 'يُحرَّر نحو $size ميغابايت، وتحتاج إلى تنزيله مجددًا قبل التسميع القادم.';
  }

  @override
  String modelDownloadOnce(Object size) {
    return 'يُنزَّل النموذج مرة واحدة (نحو $size ميغابايت)، ثم يعمل التسميع دون إنترنت.';
  }

  @override
  String juzName(Object n) {
    return 'الجزء $n';
  }

  @override
  String hizbName(Object n) {
    return 'الحزب $n';
  }

  @override
  String hizbQuarter(Object n) {
    return 'ربع الحزب $n';
  }

  @override
  String hizbHalf(Object n) {
    return 'نصف الحزب $n';
  }

  @override
  String hizbThreeQuarters(Object n) {
    return 'ثلاثة أرباع الحزب $n';
  }

  @override
  String get commaSeparator => '، ';

  @override
  String verseHeading(Object n) {
    return '— الآية $n:';
  }

  @override
  String get qTheBeautifulNamesOfAllah => 'أسماء الله الحسنى';

  @override
  String get qGotIt => 'فهمت';

  @override
  String get qShowAsAList => 'عرض كقائمة';

  @override
  String get qShowAsPages => 'عرض بالتمرير الأفقي';

  @override
  String get qAllAdhkarCompleted => 'تم إكمال جميع الأذكار';

  @override
  String get qMayAllahAcceptFromYou => 'تقبل الله منك';

  @override
  String get qMyAdhkar => 'أذكاري المخصصة';

  @override
  String get qNoAdhkarAddedYet => 'لا توجد أذكار مضافة بعد';

  @override
  String get qAddYourOwnAdhkarAnd => 'أضف أذكارك الخاصة وشاركها مع من تحب';

  @override
  String get qAddANewDhikr => 'إضافة ذكر جديد';

  @override
  String get qWriteTheDhikrHere => 'اكتب نص الذكر هنا...';

  @override
  String get qPleaseEnterTheDhikrText => 'يرجى إدخال نص الذكر';

  @override
  String get qItsVirtueOptional => 'فضل الذكر (اختياري)';

  @override
  String get qSaveChanges => 'حفظ التعديلات';

  @override
  String get qEdit => 'تعديل';

  @override
  String get qDhikrCopied => 'تم نسخ الذكر';

  @override
  String get qAreYouSureYouWant => 'هل أنت متأكد من حذف هذا الذكر؟';

  @override
  String get qEditDhikr => 'تعديل الذكر';

  @override
  String get qEid => 'عيد';

  @override
  String get qOccasion => 'مناسبة';

  @override
  String get qRecommendedFast => 'صيام مستحب';

  @override
  String get qSunnah => 'سنة';

  @override
  String get qTheHijriDateMayDiffer =>
      'قد يختلف التاريخ الهجري يوماً واحداً عن رؤية الهلال في بلدك.';

  @override
  String get qFastingIsRecommendedOnThis => 'يُستحب الصيام في هذا اليوم.';

  @override
  String get qFriday => 'يوم الجمعة';

  @override
  String get qItIsRecommendedToRead =>
      'يُستحب قراءة سورة الكهف والإكثار من الصلاة على النبي ﷺ.';

  @override
  String get qNoSpecialOccasionsOnThis => 'لا توجد مناسبات خاصة في هذا اليوم.';

  @override
  String get qTomorrow => 'غداً';

  @override
  String get qInTwoDays => 'بعد يومين';

  @override
  String get weekdaySatShort => 'السبت';

  @override
  String get weekdaySunShort => 'الأحد';

  @override
  String get weekdayMonShort => 'الاثنين';

  @override
  String get weekdayTueShort => 'الثلاثاء';

  @override
  String get weekdayWedShort => 'الأربعاء';

  @override
  String get weekdayThuShort => 'الخميس';

  @override
  String get weekdayFriShort => 'الجمعة';

  @override
  String get qUpcomingOccasions => 'المناسبات القادمة';

  @override
  String get qRegularSunnahPrayers => 'السنن الرواتب';

  @override
  String get qNightPrayer => 'قيام الليل';

  @override
  String get qQuranPortion => 'الورد القرآني';

  @override
  String get qBackToThisMonth => 'العودة إلى هذا الشهر';

  @override
  String get qVoluntaryActsAndAdhkar => 'النوافل والأذكار';

  @override
  String get qMonthDetails => 'تفصيل الشهر';

  @override
  String get qCurrentStreak => 'السلسلة الحالية';

  @override
  String get qLongestStreak => 'أطول سلسلة';

  @override
  String get qFullDaysThisMonth => 'أيام كاملة هذا الشهر';

  @override
  String get qYourDayYouPrayedThem => 'يومك: أتممتَ صلواتك، تقبّل الله منك';

  @override
  String get qYourDayTickWhatYou => 'يومك: علّم ما أدّيته';

  @override
  String get qDuasAndAdhkar => 'الأدعية والأذكار';

  @override
  String get qNotes2 => 'تنبيهات';

  @override
  String get qAboutHajj => 'تعرّف على الحج';

  @override
  String get qWhatIsHajj => 'ما هو الحج؟';

  @override
  String get qItsRulingAndConditions => 'حكمه وشروطه';

  @override
  String get qTimeOfHajj => 'زمن الحج';

  @override
  String get qVirtueOfHajj => 'فضل الحج';

  @override
  String get qPillarsAndObligationsOfHajj => 'أركان الحج وواجباته';

  @override
  String get qPermitAndRegistration => 'التصريح والتسجيل';

  @override
  String get qNoHajjWithoutAPermit => 'لا حج بلا تصريح';

  @override
  String get qOfficialSources => 'المصادر الرسمية';

  @override
  String get qNusukPlatform => 'منصة نسك';

  @override
  String get qMinistryOfHajjAndUmrah => 'وزارة الحج والعمرة';

  @override
  String get qHajjGuide => 'دليل الحاج';

  @override
  String get qLearnHajjBeforeYouTravel => 'تعلّم الحج قبل أن تسافر';

  @override
  String get qASimpleReferenceForAll =>
      'مرجع مبسّط لكل الأعمار، يشرح المناسك يوماً بيوم بأدلتها.';

  @override
  String get qReadItAtHomeAt =>
      'اقرأه في بيتك وأنت مرتاح، وأثناء الحج اترك هاتفك في جيبك وتفرّغ للعبادة.';

  @override
  String get qFirstStep => 'الخطوة الأولى';

  @override
  String get qChooseYourTypeOfHajj => 'اختر نسكك أولاً';

  @override
  String get qTamattuQiranOrIfradIt =>
      'التمتع أو القِران أو الإفراد، وهو يحدد ما تفعله بعده';

  @override
  String get qHajjAtAGlance => 'الحج في نظرة';

  @override
  String get qTheseAreTheStagesOf =>
      'هذه مراحل الحج بالترتيب. اضغط على أي مرحلة لتقرأ شرحها.';

  @override
  String get qLearnMore => 'تعرّف أكثر';

  @override
  String get qItsRulingVirtuePillarsAnd => 'حكمه وفضله وأركانه وواجباته';

  @override
  String get qWhatYouNeedBeforeBooking => 'ما تحتاجه قبل أن تحجز';

  @override
  String get qWhereDoIEnterIhram => 'من أين أحرم؟';

  @override
  String get qTheMiqatForWhereYou => 'الميقات المناسب لجهة قدومك';

  @override
  String get qIhramProhibitions => 'محظورات الإحرام';

  @override
  String get qWhatIsForbiddenInIhram => 'ما يُمنع على المحرم وما يجوز له';

  @override
  String get qSpecialRulingsAndFidya => 'أحكام خاصة والفدية';

  @override
  String get qWomenTheSickTheSacrifice => 'المرأة والمريض والهدي والفدية';

  @override
  String get qCommonMistakes => 'الأخطاء الشائعة';

  @override
  String get qMistakesManyPeopleMakeAnd => 'أخطاء يقع فيها كثيرون وصوابها';

  @override
  String get qPackingList => 'قائمة التجهيز';

  @override
  String get qWhatToTakeBeforeYou => 'ما تحتاج حمله قبل السفر';

  @override
  String get qShareAPrintableSummary => 'مشاركة ملخص للطباعة';

  @override
  String get qTypesOfHajj => 'أنواع الحج';

  @override
  String get qHowToPerformIt => 'كيف تؤديه';

  @override
  String get qSacrificeHady => 'الهدي';

  @override
  String get qLeavingIhram => 'التحلل';

  @override
  String get qBest => 'الأفضل';

  @override
  String get qTarwiyah => 'التروية';

  @override
  String get qArafah => 'عرفة';

  @override
  String get qMuzdalifah => 'مزدلفة';

  @override
  String get qDayOfSacrifice => 'يوم النحر';

  @override
  String get qTashreeq => 'التشريق';

  @override
  String get qFarewell => 'الوداع';

  @override
  String get qHisnAlMuslim => 'حُصن المسلم';

  @override
  String get qMakkahLiveHolyQuran => 'بث مكة المكرمة - قرآن كريم';

  @override
  String get qLiveFromMasjidAlHaram => 'بث مباشر من المسجد الحرام بمكة المكرمة';

  @override
  String get qMadinahLiveSunnahChannel => 'بث المدينة المنورة - السنة النبوية';

  @override
  String get qLiveSunnahChannelFromThe =>
      'بث مباشر لقناة السنة النبوية من المسجد النبوي بالمدينة المنورة';

  @override
  String get qNoInternetConnectionPleaseCheck =>
      'لا يوجد اتصال بالإنترنت، يرجى التحقق من الشبكة';

  @override
  String get qNoInternetConnection => 'لا يوجد اتصال بالإنترنت';

  @override
  String get qLiveStream => 'البث المباشر';

  @override
  String get qChooseAChannel => 'اختر القناة';

  @override
  String get qReloadTheStream => 'إعادة تحميل البث';

  @override
  String get qTryAgain => 'إعادة المحاولة';

  @override
  String get qLive => 'مباشر';

  @override
  String get qSearchForAProphet => 'ابحث عن نبي...';

  @override
  String get qNoResults => 'لا توجد نتائج';

  @override
  String get qTheWholeStoryWasCopied => 'تم نسخ القصة بالكامل';

  @override
  String get qTheStory => 'القصة';

  @override
  String get qLessons => 'الدروس والعبَر';

  @override
  String get qLessonsDrawnFromTheStory => 'دروس مستخلصة من نص القصة أعلاه';

  @override
  String get qCopyTheStory => 'نسخ القصة';

  @override
  String get qPrevious => 'السابق';

  @override
  String get qNext => 'التالي';

  @override
  String get qSource => 'المصدر';

  @override
  String get qBeingSourced => 'قيد التوثيق';

  @override
  String get qAll => 'الكل';

  @override
  String get qFavourites2 => 'المفضلة';

  @override
  String get qReciters => 'القراء';

  @override
  String get qVariousRecitations => 'تلاوات متنوعة';

  @override
  String get qAdhkarAndCalm => 'أذكار وسكينة';

  @override
  String get qTafsirAndSciences => 'تفسير وعلوم';

  @override
  String get qTranslationsOfMeanings => 'ترجمات المعاني';

  @override
  String get qNoFavouriteStations => 'لا توجد إذاعات في المفضلة';

  @override
  String get qTapTheHeartBesideAny =>
      'اضغط على القلب بجانب أي إذاعة لتجدها هنا.';

  @override
  String get qTryAnotherSearchWordOr => 'جرّب كلمة بحث أخرى أو غيّر التصنيف.';

  @override
  String get qSearchForAReciterOr => 'ابحث عن قارئ أو إذاعة';

  @override
  String get qConnecting => 'جارٍ الاتصال…';

  @override
  String get qLoading => 'جارٍ التحميل…';

  @override
  String get qCouldNotPlay => 'تعذّر التشغيل';

  @override
  String get qTapPlayOrChooseFrom => 'اضغط تشغيل أو اختر من القائمة';

  @override
  String get qPreviousStation => 'الإذاعة السابقة';

  @override
  String get qNextStation => 'الإذاعة التالية';

  @override
  String get qSleepTimerCancelled => 'تم إلغاء مؤقت النوم';

  @override
  String get qReadyToPlay => 'جاهز للتشغيل';

  @override
  String get qNoConnection => 'لا يوجد اتصال';

  @override
  String get qChooseAStationToListen => 'اختر إذاعة للاستماع';

  @override
  String get qNoInternetConnectionTheStream =>
      'لا يوجد اتصال بالإنترنت. سيعود البث تلقائياً عند توفر الاتصال.';

  @override
  String get qCouldNotConnectToThis =>
      'تعذّر الاتصال بهذه الإذاعة. حاول مرة أخرى أو اختر إذاعة أخرى.';

  @override
  String get qSleepTimer => 'مؤقت النوم';

  @override
  String get qRemoveFromFavourites2 => 'إزالة من المفضلة';

  @override
  String get qAddToFavourites2 => 'إضافة إلى المفضلة';

  @override
  String get q1Hour => 'ساعة';

  @override
  String get q2Hours => 'ساعتان';

  @override
  String get q15Hours => 'ساعة ونصف';

  @override
  String get qTheStreamFadesOutAfter =>
      'يتوقف البث تدريجياً بعد المدة التي تختارها.';

  @override
  String get qCancelTheTimer => 'إلغاء المؤقت';

  @override
  String get qByLandOrSea => 'براً وبحراً';

  @override
  String get qByAir => 'جواً';

  @override
  String get qLivingNearby => 'مقيم قريب';

  @override
  String get qForEveryone => 'على الجميع';

  @override
  String get qForMenOnly => 'على الرجال فقط';

  @override
  String get qForWomenOnly => 'على النساء فقط';

  @override
  String get qAboutUmrah => 'تعرّف على العمرة';

  @override
  String get qWhatIsUmrah => 'ما هي العمرة؟';

  @override
  String get qVirtueOfUmrah => 'فضل العمرة';

  @override
  String get qWhatUmrahIsMadeOf => 'مما تتكوّن العمرة';

  @override
  String get qWhenIsItDoneAnd => 'متى تؤدّى وكم تستغرق؟';

  @override
  String get qEachDirectionHasAMiqat =>
      'لكل جهة ميقات حدّده النبي ﷺ. كيف ستصل إلى مكة؟';

  @override
  String get qTheFiveMiqats => 'المواقيت الخمسة';

  @override
  String get qAnIllustrationOfDirectionsNot =>
      'مخطط توضيحي للاتجاهات وليس بمقياس رسم. اضغط على ميقات لتفاصيله.';

  @override
  String get qOrChooseWhereYouAre => 'أو اختر من أين أنت قادم';

  @override
  String get qWhereDoYouLive => 'أين تقيم؟';

  @override
  String get qTheBasisOfTheMiqats => 'الأصل في المواقيت';

  @override
  String get qWhatIsAllowedInIhram => 'ما يجوز للمحرم';

  @override
  String get qUmrahAtAGlance => 'العمرة في نظرة';

  @override
  String get qTheseAreTheRitesOf =>
      'هذه مناسك العمرة بالترتيب. اضغط على أي منسك لتقرأ شرحه.';

  @override
  String get qItsMeaningVirtueAndPillars => 'معناها وفضلها وأركانها';

  @override
  String get qHowToPerformIt2 => 'كيف تؤديها';

  @override
  String get qYourMiqat => 'ميقاتك';

  @override
  String get qNorth => 'الشمال ↑';

  @override
  String get qMakkah => 'مكة';

  @override
  String get qClearTheTicks => 'مسح العلامات';

  @override
  String get qUntickAllItems => 'هل تريد إلغاء تحديد كل العناصر؟';

  @override
  String get qAllReadyHaveAnEasy => 'كل شيء جاهز، سفراً ميسّراً';

  @override
  String get qYourPacking => 'تجهيزاتك';

  @override
  String get qLargerText => 'تكبير الخط';

  @override
  String get qSmallerText => 'تصغير الخط';

  @override
  String get qLearnUmrahBeforeYouTravel => 'تعلّم العمرة قبل أن تسافر';

  @override
  String get qASimpleInteractiveReferenceExplaining =>
      'مرجع مبسّط تفاعلي، يشرح المناسك بالترتيب بأدلتها.';

  @override
  String get qReadItAtHomeAt2 =>
      'اقرأه في بيتك وأنت مرتاح، وأثناء العمرة اترك هاتفك في جيبك وتفرّغ للعبادة.';

  @override
  String get qYouFinishedTheGuide => 'انتهيت من الدليل';

  @override
  String get qKnowingTheseMistakesBeforeYou =>
      'معرفة هذه الأخطاء قبل السفر تُجنّبك الوقوع فيها.';

  @override
  String get qMistake => 'الخطأ';

  @override
  String get qCorrect => 'الصواب';

  @override
  String get qIhram => 'الإحرام';

  @override
  String get qEnteringTheHaram => 'دخول الحرم';

  @override
  String get qTawaf => 'الطواف';

  @override
  String get qTwoRakAhsOfTawaf => 'ركعتا الطواف';

  @override
  String get qSaI => 'السعي';

  @override
  String get qShorteningTheHair => 'التقصير';

  @override
  String get qPillar => 'ركن';

  @override
  String gregorianTwoMonths(Object from, Object to, Object year) {
    return '$from - $to $year م';
  }

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعد $count يوماً',
      few: 'بعد $count أيام',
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
    return '$weekday $day $month $year م';
  }

  @override
  String hajjStage(Object day, Object n, Object total) {
    return '$day · المرحلة $n من $total';
  }

  @override
  String get externalSiteWarning =>
      'يفتح الزر موقعاً خارجياً. تأكد من أنك على الموقع الرسمي قبل إدخال أي بيانات أو دفع أي مبلغ.';

  @override
  String talbiyahSay(Object talbiyah) {
    return 'تقول عند الإحرام: $talbiyah';
  }

  @override
  String get storyUnderReview =>
      'نص هذه القصة قيد المراجعة، وسيُستبدل بنص موثّق من كتب أهل العلم مع ذكر المصدر. ما يُنقل من القصص هنا يجب مراجعته على المصادر المعتمدة.';

  @override
  String sourceBookAuthor(Object book, Object author) {
    return 'المصدر: $book - $author';
  }

  @override
  String radioStopsIn(Object minutes) {
    return 'سيتوقف البث بعد $minutes دقيقة';
  }

  @override
  String minutesShort(Object minutes) {
    return '$minutes دقيقة';
  }

  @override
  String umrahStep(Object n, Object total) {
    return 'المنسك $n من $total';
  }

  @override
  String evidenceLabel(Object evidence) {
    return 'الدليل: $evidence';
  }

  @override
  String get guideDisclaimer =>
      'المحتوى ملخّص من القرآن والسنة وإرشادات وزارة الحج والعمرة وفتاوى أهل العلم. وللمسائل الخاصة بحالتك راجع أهل العلم الثقات.';

  @override
  String nextTitle(Object title) {
    return 'التالي: $title';
  }

  @override
  String get fullDateFormat => 'EEEE، d MMMM yyyy';

  @override
  String translationSource(String source) {
    return 'الترجمة: $source';
  }

  @override
  String get arabicOnlyNotice => 'هذا المحتوى متوفر بالعربية حالياً.';
}
