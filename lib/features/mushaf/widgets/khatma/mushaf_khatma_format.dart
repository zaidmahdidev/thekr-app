import 'package:intl/intl.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_khatma.dart';

/// Arabic wording of the khatma screens: counts with the right noun form,
/// dates, and where a portion runs.
class MushafKhatmaFormat {
  MushafKhatmaFormat._();

  static String _count(
    int n,
    String one,
    String two,
    String few,
    String many,
  ) => n == 1
      ? one
      : n == 2
      ? two
      : n <= 10
      ? '${AppDigits.of(n)} $few'
      : '${AppDigits.of(n)} $many';

  static String pages(int n) =>
      _count(n, 'صفحة واحدة', 'صفحتان', 'صفحات', 'صفحة');

  static String days(int n) => _count(n, 'يوم واحد', 'يومان', 'أيام', 'يومًا');

  static String date(DateTime d) => DateFormat('d MMMM', 'ar').format(d);

  /// «البقرة ٢٦ ← آل عمران ٣٠»: first verse of [from] to last verse of [to].
  static String range(int from, int to) {
    final first = MushafEngine.firstAyahOfPage(from);
    final lastPage = MushafEngine.ayahsOfPage(to);
    final last = lastPage.isEmpty ? null : lastPage.last;
    String ref(dynamic a) =>
        '${MushafEngine.surah(a.surah)?.plainName ?? ''} ${AppDigits.of(a.number)}';
    if (first == null || last == null) {
      return 'الصفحات ${AppDigits.of(from)}–${AppDigits.of(to)}';
    }
    return '${ref(first)} ← ${ref(last)}';
  }

  static String portion(MushafKhatmaToday t) => range(t.fromPage, t.toPage);

  /// «حوالي جزء ونصف يوميًا» for a daily page count (20 pages ≈ a juz).
  static String dailyJuz(int pagesPerDay) {
    final juz = pagesPerDay / 20;
    if (juz < 0.4) return 'أقل من نصف جزء يوميًا';
    if (juz < 0.75) return 'حوالي نصف جزء يوميًا';
    if (juz < 1.25) return 'حوالي جزء يوميًا';
    if (juz < 1.75) return 'حوالي جزء ونصف يوميًا';
    return 'حوالي ${AppDigits.of(juz.round())} أجزاء يوميًا';
  }
}
