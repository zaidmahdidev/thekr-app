import 'package:intl/intl.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_khatma.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// Wording of the khatma screens: counts with the right noun form,
/// dates, and where a portion runs.
class MushafKhatmaFormat {
  MushafKhatmaFormat._();

  static String pages(int n) => AppLanguage.l10n.pagesCount(n);

  static String days(int n) => AppLanguage.l10n.daysCount(n);

  static String date(DateTime d) => DateFormat('d MMMM', AppLanguage.code).format(d);

  /// «البقرة ٢٦ ← آل عمران ٣٠»: first verse of [from] to last verse of [to].
  static String range(int from, int to) {
    final first = MushafEngine.firstAyahOfPage(from);
    final lastPage = MushafEngine.ayahsOfPage(to);
    final last = lastPage.isEmpty ? null : lastPage.last;
    String ref(dynamic a) =>
        '${MushafEngine.surah(a.surah)?.displayName ?? ''} ${AppDigits.of(a.number)}';
    if (first == null || last == null) {
      return AppLanguage.l10n.pagesRange(AppDigits.of(from), AppDigits.of(to));
    }
    return '${ref(first)} ← ${ref(last)}';
  }

  static String portion(MushafKhatmaToday t) => range(t.fromPage, t.toPage);

  /// «حوالي جزء ونصف يوميًا» for a daily page count (20 pages ≈ a juz).
  static String dailyJuz(int pagesPerDay) {
    final juz = pagesPerDay / 20;
    if (juz < 0.4) return AppLanguage.l10n.qLessThanHalfAJuz;
    if (juz < 0.75) return AppLanguage.l10n.qAboutHalfAJuzA;
    if (juz < 1.25) return AppLanguage.l10n.qAboutOneJuzADay;
    if (juz < 1.75) return AppLanguage.l10n.qAboutOneAndAHalf;
    return AppLanguage.l10n.aboutJuzDaily(AppDigits.of(juz.round()));
  }
}
