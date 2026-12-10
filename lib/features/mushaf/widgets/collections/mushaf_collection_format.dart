import 'package:intl/intl.dart' as intl;
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';

/// Texts of the collections UI: verse references and Arabic dates written
/// with the digits 0-9.
class MushafCollectionFormat {
  MushafCollectionFormat._();

  static String time(DateTime at) =>
      AppDigits.latin(intl.DateFormat('h:mm a', 'ar').format(at));

  /// "اليوم" / "أمس" / "3 ديسمبر" / "3 ديسمبر 2025".
  static String day(DateTime at) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final that = DateTime(at.year, at.month, at.day);
    final diff = today.difference(that).inDays;
    if (diff == 0) return 'اليوم';
    if (diff == 1) return 'أمس';
    final pattern = at.year == now.year ? 'd MMMM' : 'd MMMM yyyy';
    return AppDigits.latin(intl.DateFormat(pattern, 'ar').format(at));
  }

  /// Time alone for today, otherwise the day and the time.
  static String stamp(DateTime at) {
    final d = day(at);
    return d == 'اليوم' ? time(at) : '$d · ${time(at)}';
  }

  /// "21. الأنبياء".
  static String surahLine(MushafAyah ayah) {
    final name = MushafEngine.surah(ayah.surah)?.plainName ?? '';
    return '${AppDigits.of(ayah.surah)}. $name';
  }

  /// "الأنبياء : 14".
  static String verseRef(MushafAyah ayah) {
    final name = MushafEngine.surah(ayah.surah)?.plainName ?? '';
    return '$name : ${AppDigits.of(ayah.number)}';
  }

  static String page(int page) => 'الصفحة ${AppDigits.of(page)}';

  /// "آية واحدة" / "آيتان" / "5 آيات" / "11 آية".
  static String ayahCount(int n) {
    if (n == 0) return 'لا آيات';
    if (n == 1) return 'آية واحدة';
    if (n == 2) return 'آيتان';
    if (n <= 10) return '${AppDigits.of(n)} آيات';
    return '${AppDigits.of(n)} آية';
  }
}
