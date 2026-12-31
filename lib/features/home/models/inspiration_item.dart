import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/core/localization/app_language.dart';

enum InspirationType {
  ayah,
  hadith,
  dhikr;

  String get label {
    switch (this) {
      case InspirationType.ayah:
        return AppLanguage.l10n.ayahOfDay;
      case InspirationType.hadith:
        return AppLanguage.l10n.hadithOfDay;
      case InspirationType.dhikr:
        return AppLanguage.l10n.dhikrOfDay;
    }
  }

  AppIconData get icon {
    switch (this) {
      case InspirationType.ayah:
        return HugeIcons.strokeRoundedBookOpenText;
      case InspirationType.hadith:
        return HugeIcons.strokeRoundedQuoteDown;
      case InspirationType.dhikr:
        return HugeIcons.strokeRoundedSparkles;
    }
  }
}

/// Location of a verse in the Mushaf, used to draw it with the page font.
class AyahRef {
  final int surah;
  final int ayah;
  final int page;

  const AyahRef({required this.surah, required this.ayah, required this.page});
}

/// One daily inspiration (verse, hadith or dhikr) shown on the home screen.
class InspirationItem {
  final InspirationType type;

  /// Main text shown on the card, in the details sheet and when shared.
  final String content;

  /// Short line under the text on the card (source or virtue).
  final String footer;

  /// Source line used on the shared image and in the details sheet.
  final String source;

  /// Optional longer explanation, shown in the details sheet only.
  final String? note;

  /// Set for verses only.
  final AyahRef? ayah;

  const InspirationItem({
    required this.type,
    required this.content,
    required this.footer,
    required this.source,
    this.note,
    this.ayah,
  });
}
