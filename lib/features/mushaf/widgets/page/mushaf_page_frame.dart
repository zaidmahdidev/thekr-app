import 'package:flutter/material.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/quran_text.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_page_ribbon.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// Arabic ordinal of a juz, as printed in the Mushaf margin.
const _juzOrdinals = [
  'الأول',
  'الثاني',
  'الثالث',
  'الرابع',
  'الخامس',
  'السادس',
  'السابع',
  'الثامن',
  'التاسع',
  'العاشر',
  'الحادي عشر',
  'الثاني عشر',
  'الثالث عشر',
  'الرابع عشر',
  'الخامس عشر',
  'السادس عشر',
  'السابع عشر',
  'الثامن عشر',
  'التاسع عشر',
  'العشرون',
  'الحادي والعشرون',
  'الثاني والعشرون',
  'الثالث والعشرون',
  'الرابع والعشرون',
  'الخامس والعشرون',
  'السادس والعشرون',
  'السابع والعشرون',
  'الثامن والعشرون',
  'التاسع والعشرون',
  'الثلاثون',
];

/// The juz's name: its ordinal in words in Arabic, its number otherwise.
String mushafJuzName(int juz) => AppLanguage.isArabic
    ? 'الجزء ${_juzOrdinals[(juz - 1).clamp(0, 29)]}'
    : AppLanguage.l10n.juzName(juz);

/// "الحزب ٣٣", "ربع الحزب ٣٣", "نصف الحزب ٣٣", "ثلاثة أرباع الحزب ٣٣".
String mushafQuarterName(int quarter) {
  final hizb = (quarter - 1) ~/ 4 + 1;
  final n = QuranText.digits(hizb);
  final l10n = AppLanguage.l10n;
  return switch ((quarter - 1) % 4) {
    1 => l10n.hizbQuarter(n),
    2 => l10n.hizbHalf(n),
    3 => l10n.hizbThreeQuarters(n),
    _ => l10n.hizbName(n),
  };
}

/// Margin text above the page: the surah on one side, juz and hizb on the
/// other, as in a printed Mushaf.
class MushafPageHeader extends StatelessWidget {
  const MushafPageHeader({
    super.key,
    required this.page,
    required this.palette,
  });

  final int page;
  final MushafPalette palette;

  @override
  Widget build(BuildContext context) {
    final surah = MushafEngine.surah(MushafEngine.surahOfPage(page));
    final style = context.textStyles.labelLarge?.copyWith(
      color: palette.frame,
      fontWeight: FontWeight.w600,
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.insets.md),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${mushafJuzName(MushafEngine.juzOfPage(page))}'
              '${AppLanguage.l10n.commaSeparator}'
              '${mushafQuarterName(MushafEngine.quarterOfPage(page))}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          SizedBox(width: context.insets.sm),
          if (surah != null)
            Text(
              surah.plainName,
              style: style?.copyWith(fontWeight: FontWeight.bold),
            ),
          // «آخر قراءة» on this page, in one tap.
          MushafPageRibbon(page: page, palette: palette),
        ],
      ),
    );
  }
}
