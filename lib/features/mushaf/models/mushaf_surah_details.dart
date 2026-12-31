import 'package:flutter/foundation.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// What is known about a surah, section by section (from the Quranic
/// Encyclopedia of Quranpedia). A section the source has nothing for is
/// empty and is not shown.
@immutable
class MushafSurahDetails {
  final String intro;
  final String names;
  final String purposes;
  final String topics;
  final String revelation;
  final String grace;
  final String prophet;

  /// Its order of revelation, and how many words it has.
  final int? descent;
  final int? words;

  const MushafSurahDetails({
    required this.intro,
    required this.names,
    required this.purposes,
    required this.topics,
    required this.revelation,
    required this.grace,
    required this.prophet,
    required this.descent,
    required this.words,
  });

  factory MushafSurahDetails.fromJson(Map<String, dynamic> json) {
    String text(String key) => (json[key] as String?)?.trim() ?? '';
    return MushafSurahDetails(
      intro: text('intro'),
      names: text('names'),
      purposes: text('purposes'),
      topics: text('topics'),
      revelation: text('revelation'),
      grace: text('grace'),
      prophet: text('prophet'),
      descent: int.tryParse(text('descent')),
      words: int.tryParse(text('words')),
    );
  }

  /// The sections to show, in reading order, with their titles.
  List<(String, String)> get sections => [
    (AppLanguage.l10n.surahSectionIntro, intro),
    (AppLanguage.l10n.surahSectionNames, names),
    (AppLanguage.l10n.surahSectionPurposes, purposes),
    (AppLanguage.l10n.surahSectionTopics, topics),
    (AppLanguage.l10n.surahSectionRevelation, revelation),
    (AppLanguage.l10n.surahSectionGrace, grace),
    (AppLanguage.l10n.surahSectionProphet, prophet),
  ].where((s) => s.$2.isNotEmpty).toList();
}
