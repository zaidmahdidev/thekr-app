import 'package:flutter_test/flutter_test.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_khatma_planner.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_khatma.dart';

MushafKhatma k({
  required DateTime start,
  int days = 30,
  Set<int> read = const {},
  MushafKhatmaCatchUp c = MushafKhatmaCatchUp.redistribute,
}) => MushafKhatma(
  id: 't',
  name: 't',
  fromPage: 1,
  toPage: 604,
  startDate: start,
  days: days,
  split: MushafKhatmaSplit.pages,
  catchUp: c,
  read: read,
  log: const {},
  doneDays: const {},
  today: null,
  reminderMinutes: null,
  notificationId: 200,
  createdAt: start,
  finishedAt: null,
);

void main() {
  final now = DateTime(2026, 12, 9, 15);
  final today = DateTime(2026, 12, 9);
  test('day one: 604/30 = 21 pages, ends on day 30', () {
    final x = k(start: today);
    expect(MushafKhatmaPlanner.perDay(x, now), 21);
    final p = MushafKhatmaPlanner.portionFor(x, now)!;
    expect([p.fromPage, p.toPage], [1, 21]);
    expect(MushafKhatmaPlanner.expectedEnd(x, now), DateTime(2027, 1, 7));
  });
  test('missed days are spread over the rest (redistribute)', () {
    // Day 11 with 10 days of reading done (210 pages): 394 left over 20 days.
    final x = k(
      start: DateTime(2026, 11, 29),
      read: {for (var p = 1; p <= 210; p++) p},
    );
    expect(MushafKhatmaPlanner.perDay(x, now), 20);
    expect(MushafKhatmaPlanner.portionFor(x, now)!.fromPage, 211);
  });
  test('past the deadline: the plan rate, not the whole rest', () {
    final x = k(
      start: DateTime(2026, 11, 20),
      days: 7,
      read: {for (var p = 1; p <= 100; p++) p},
    );
    expect(MushafKhatmaPlanner.overdue(x, now), isTrue);
    expect(MushafKhatmaPlanner.perDay(x, now), 87); // ceil(604/7)
    final end = MushafKhatmaPlanner.expectedEnd(x, now);
    expect(end.isAfter(today), isTrue); // 504 left at 87/day -> 6 days
    expect(end, DateTime(2026, 12, 14));
  });
  test('extend keeps the daily size; the end moves', () {
    final x = k(
      start: DateTime(2026, 11, 29),
      c: MushafKhatmaCatchUp.extend,
      read: {for (var p = 1; p <= 105; p++) p},
    );
    expect(MushafKhatmaPlanner.perDay(x, now), 21);
    expect(
      MushafKhatmaPlanner.expectedEnd(x, now),
      DateTime(2027, 1, 1),
    ); // 499/21 = 24 days
  });
}
