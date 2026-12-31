import 'package:package_info_plus/package_info_plus.dart';
import 'package:thekr_app/core/localization/app_language.dart';

class AppConstants {
  static String get appName => AppLanguage.l10n.appNameShort;
  static String appVersion = '';

  /// The build number (the number after the "+" in pubspec's version).
  static String buildNumber = '';

  /// "1.4.0 (66)": the version with its build number, or just the version when
  /// the build number is not known.
  static String get versionLabel =>
      buildNumber.isEmpty ? appVersion : '$appVersion ($buildNumber)';

  // Initialize app constants (to be called in main)
  static Future<void> init() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      appVersion = packageInfo.version;
      buildNumber = packageInfo.buildNumber;
    } catch (e) {
      // Keep default if it fails
    }
  }

  // Package Name (تأكد من مطابقتها لما هو موجود في الـ AndroidManifest)
  static const String packageName = 'com.zaid.thekr_app';

  // App Links
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$packageName';
  static const String appStoreUrl =
      'https://apps.apple.com/app/idYOUR_APP_ID'; // for ios

  // Social Media & Support
  static const String supportEmail = 'zaidmhdi33@gmail.com';
  static const String whatsappNumber = '+966559291894';
  static const String developerNumber = '+966559291894';

  // Sharing Text
  static String get shareMessage => AppLanguage.l10n.shareAppMessage(playStoreUrl);

  // Social Links
  static const String websiteUrl = 'https://zaidmahdi.vercel.app';
  static const String githubUrl = 'https://github.com/zaidmahdidev/thekr-app';
  static String get developerName => AppLanguage.l10n.developerName;
  static const String privacyPolicyUrl =
      'https://zaidmahdidev.github.io/privacy-policy-thekr/';
}
