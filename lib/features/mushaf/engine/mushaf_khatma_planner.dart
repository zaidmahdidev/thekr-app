import 'dart:math' as math;

import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_khatma.dart';

/// State of one day of a khatma, for its calendar.
enum MushafKhatmaDayState { done, partial, missed, today, upcoming }

/// The arithmetic of a khatma: how much each day holds, where today's
/// portion runs, when it will end, and how the days went. Pure functions of
/// the khatma and the date, so the screens and the reminders agree.
class MushafKhatmaPlanner {
  MushafKhatmaPlanner._();

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// Days since the start (0 on the first day). Rounded, so a daylight
  /// saving shift does not lose a day.
  static int dayIndex(MushafKhatma k, DateTime now) =>
      (dateOnly(now).difference(k.startDate).inHours / 24).round();

  static int remaining(MushafKhatma k) => k.totalPages - k.readCount;

  /// First page of the range not read yet, or null when all are read.
  static int? firstUnread(MushafKhatma k) {
    for (var p = k.fromPage; p <= k.toPage; p++) {
      if (!k.read.contains(p)) return p;
    }
    return null;
  }

  /// Whether [now] is past the planned last day.
  static bool overdue(MushafKhatma k, DateTime now) =>
      dayIndex(k, now) >= k.days;

  /// Pages a day holds, as the plan stands on [now]. Redistributing spreads
  /// the rest over the days left; past the planned end there are none left,
  /// so it goes on at the plan's own rate instead of piling the whole rest
  /// on one day.
  static int perDay(MushafKhatma k, DateTime now) {
    final planRate = math.max(1, (k.totalPages / k.days).ceil());
    if (k.catchUp == MushafKhatmaCatchUp.extend || overdue(k, now)) {
      return planRate;
    }
    final left = k.days - dayIndex(k, now);
    return math.max(1, (remaining(k) / left).ceil());
  }

  /// The portion for [now]'s day, from the first unread page. Null when the
  /// khatma is read through.
  static MushafKhatmaToday? portionFor(MushafKhatma k, DateTime now) {
    final from = firstUnread(k);
    if (from == null) return null;
    var to = math.min(k.toPage, from + perDay(k, now) - 1);
    if (k.split == MushafKhatmaSplit.quarters) to = _snapToQuarter(k, from, to);
    return MushafKhatmaToday(day: dayKey(now), fromPage: from, toPage: to);
  }

  static List<int>? _quarterEnds;

  /// The page ending the hizb quarter nearest to [to] (never before
  /// [from]), so the day stops at the end of a passage.
  static int _snapToQuarter(MushafKhatma k, int from, int to) {
    final ends = _quarterEnds ??= [
      for (final a in MushafEngine.quarterStarts())
        if (a.page > 1) a.page - 1,
      MushafEngine.pageCount,
    ];
    var best = to;
    var bestGap = 1 << 30;
    for (final end in ends) {
      if (end < from || end > k.toPage) continue;
      final gap = (end - to).abs();
      if (gap < bestGap) {
        best = end;
        bestGap = gap;
      }
    }
    return best;
  }

  /// Whether every page of today's portion is read.
  static bool todayDone(MushafKhatma k) {
    final t = k.today;
    if (t == null) return false;
    for (var p = t.fromPage; p <= t.toPage; p++) {
      if (!k.read.contains(p)) return false;
    }
    return true;
  }

  /// Pages of today's portion read so far.
  static int todayRead(MushafKhatma k) {
    final t = k.today;
    if (t == null) return 0;
    var n = 0;
    for (var p = t.fromPage; p <= t.toPage; p++) {
      if (k.read.contains(p)) n++;
    }
    return n;
  }

  /// The day the khatma should end, as things stand.
  static DateTime expectedEnd(MushafKhatma k, DateTime now) {
    if (k.catchUp == MushafKhatmaCatchUp.redistribute && !overdue(k, now)) {
      return k.startDate.add(Duration(days: k.days - 1));
    }
    final daysLeft = (remaining(k) / perDay(k, now)).ceil();
    final from = dateOnly(now).add(Duration(days: todayDone(k) ? 1 : 0));
    return from.add(Duration(days: math.max(0, daysLeft - 1)));
  }

  /// Days in a row with some reading, ending today (or yesterday, when
  /// today has none yet).
  static int streak(MushafKhatma k, DateTime now) {
    var day = dateOnly(now);
    if ((k.log[dayKey(day)] ?? 0) == 0) {
      day = day.subtract(const Duration(days: 1));
    }
    var n = 0;
    while ((k.log[dayKey(day)] ?? 0) > 0) {
      n++;
      day = day.subtract(const Duration(days: 1));
    }
    return n;
  }

  /// Every day of the plan, from the start to the expected end.
  static List<(DateTime, MushafKhatmaDayState)> calendar(
    MushafKhatma k,
    DateTime now,
  ) {
    final today = dateOnly(now);
    final last = k.finishedAt != null
        ? dateOnly(k.finishedAt!)
        : expectedEnd(k, now);
    final days = <(DateTime, MushafKhatmaDayState)>[];
    for (
      var d = k.startDate;
      !d.isAfter(last);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      final key = dayKey(d);
      final state = k.doneDays.contains(key)
          ? MushafKhatmaDayState.done
          : d == today
          ? MushafKhatmaDayState.today
          : d.isAfter(today)
          ? MushafKhatmaDayState.upcoming
          : (k.log[key] ?? 0) > 0
          ? MushafKhatmaDayState.partial
          : MushafKhatmaDayState.missed;
      days.add((d, state));
    }
    return days;
  }
}
