import 'dart:ui';

import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/l10n/gen/l10n.dart';

/// The language the app speaks, chosen in the settings and kept on this
/// device only (it is not backed up with the account).
class AppLanguage {
  AppLanguage._();

  static const _key = 'languageCode';

  /// Codes of the languages the app is written in, the first the default.
  static List<String> get codes =>
      L10n.supportedLocales.map((l) => l.languageCode).toList();

  /// Each language's name written in itself, as language pickers show it.
  static const names = {'ar': 'العربية', 'en': 'English'};

  /// The current language code.
  static String code = 'ar';

  static bool get isArabic => code == 'ar';

  /// Texts in the current language, for code with no [BuildContext]
  /// (notifications, services, enums). Screens use `context.l10n`.
  static L10n get l10n => lookupL10n(Locale(code));

  /// Reads the saved language. A first install follows the phone's
  /// language (English for a language the app is not written in); people
  /// who used the app before it spoke other languages keep Arabic, so
  /// nothing changes for them by itself. Call right after
  /// [CacheHelper.init], before anything else is saved.
  static void init() {
    final saved = CacheHelper.getData(key: _key);
    if (saved is String && codes.contains(saved)) {
      code = saved;
      return;
    }
    final firstInstall = CacheHelper.sharedPreferences.getKeys().isEmpty;
    final phone = PlatformDispatcher.instance.locale.languageCode;
    code = !firstInstall
        ? 'ar'
        : codes.contains(phone)
        ? phone
        : 'en';
    CacheHelper.saveData(key: _key, value: code);
  }

  static void set(String value) {
    if (!codes.contains(value)) return;
    code = value;
    CacheHelper.saveData(key: _key, value: value);
  }
}
