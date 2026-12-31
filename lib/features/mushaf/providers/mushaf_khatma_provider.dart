import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_khatma_planner.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_khatma_reminders.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_khatma.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// Something worth telling the user about a khatma.
sealed class MushafKhatmaEvent {
  final MushafKhatma khatma;
  const MushafKhatmaEvent(this.khatma);
}

/// Today's portion was read through.
class MushafWirdDone extends MushafKhatmaEvent {
  const MushafWirdDone(super.khatma);
}

/// The whole khatma was read through. For a continuous khatma, [next] is
/// the one that started in its place.
class MushafKhatmaFinished extends MushafKhatmaEvent {
  const MushafKhatmaFinished(super.khatma, {this.next});

  final MushafKhatma? next;
}

/// The user's khatmas, active and finished, kept as JSON under a `mushaf.`
/// key (so the account backup carries them).
///
/// Reading is recorded two ways: a page that stays on screen a few seconds
/// counts as read ([visit]), and «قرأت حتى هنا» marks a stretch at once
/// ([markUpTo]) for reading done away from the screen.
class MushafKhatmaNotifier extends StateNotifier<List<MushafKhatma>> {
  MushafKhatmaNotifier() : super(_read()) {
    rollDay();
  }

  static const _key = 'mushaf.khatmas';

  /// How long a page must stay on screen to count as read.
  static const dwell = Duration(seconds: 6);

  static final _random = Random();
  final _events = StreamController<MushafKhatmaEvent>.broadcast();
  Timer? _dwell;

  Stream<MushafKhatmaEvent> get events => _events.stream;

  List<MushafKhatma> get active => [
    for (final k in state)
      if (!k.finished) k,
  ];

  /// The khatmas as stored (no provider needed), e.g. at startup.
  static List<MushafKhatma> stored() => _read();

  static List<MushafKhatma> _read() {
    try {
      final raw = CacheHelper.getData(key: _key);
      if (raw is! String || raw.isEmpty) return const [];
      return List.unmodifiable([
        for (final e in jsonDecode(raw) as List)
          MushafKhatma.fromJson(Map<String, dynamic>.from(e as Map)),
      ]);
    } catch (e) {
      debugPrint('MushafKhatma: unreadable data: $e');
      return const [];
    }
  }

  void _commit(List<MushafKhatma> next, {bool reminders = false}) {
    state = List.unmodifiable(next);
    CacheHelper.saveData(
      key: _key,
      value: jsonEncode([for (final k in next) k.toJson()]),
    );
    if (reminders) unawaited(MushafKhatmaReminders.sync(next));
  }

  void _update(String id, MushafKhatma Function(MushafKhatma) f) =>
      _commit([for (final k in state) k.id == id ? f(k) : k]);

  MushafKhatma? byId(String id) => state.where((k) => k.id == id).firstOrNull;

  /// Starts a khatma today over [fromPage]..[toPage] in [days] days.
  MushafKhatma create({
    required String name,
    required int fromPage,
    required int toPage,
    required int days,
    required MushafKhatmaSplit split,
    required MushafKhatmaCatchUp catchUp,
    int? reminderMinutes,
    bool continuous = false,
    int round = 1,
    bool commit = true,
  }) {
    final now = DateTime.now();
    final used = {for (final k in state) k.notificationId};
    var nid = MushafKhatmaReminders.firstId;
    while (used.contains(nid) && nid < MushafKhatmaReminders.lastId) {
      nid++;
    }
    var k = MushafKhatma(
      id:
          '${now.microsecondsSinceEpoch.toRadixString(36)}'
          '${_random.nextInt(1 << 20).toRadixString(36)}',
      name: name.trim().isEmpty ? AppLanguage.l10n.qKhatma : name.trim(),
      fromPage: fromPage,
      toPage: toPage,
      startDate: MushafKhatmaPlanner.dateOnly(now),
      days: max(1, days),
      split: split,
      catchUp: catchUp,
      read: const {},
      log: const {},
      doneDays: const {},
      today: null,
      reminderMinutes: reminderMinutes,
      continuous: continuous,
      round: round,
      notificationId: nid,
      createdAt: now,
      finishedAt: null,
    );
    k = k.copyWith(today: () => MushafKhatmaPlanner.portionFor(k, now));
    if (commit) _commit([...state, k], reminders: true);
    return k;
  }

  /// Sets each active khatma's portion for the new day (once per day, so
  /// the portion does not move while the user reads).
  void rollDay() {
    final now = DateTime.now();
    final key = MushafKhatmaPlanner.dayKey(now);
    var changed = false;
    final next = [
      for (final k in state)
        if (!k.finished && k.today?.day != key)
          () {
            changed = true;
            return k.copyWith(
              today: () => MushafKhatmaPlanner.portionFor(k, now),
            );
          }()
        else
          k,
    ];
    if (changed) _commit(next);
  }

  /// The reader shows [pages]: after [dwell] on them they count as read.
  void visit(List<int> pages) {
    _dwell?.cancel();
    final relevant = [
      for (final p in pages)
        if (active.any((k) => p >= k.fromPage && p <= k.toPage)) p,
    ];
    if (relevant.isEmpty) return;
    _dwell = Timer(dwell, () => _markRead(relevant));
  }

  /// The reader went away from the pages (closed, mode switched).
  void leave() => _dwell?.cancel();

  /// «قرأت حتى هنا»: marks the khatma read from today's start to [page].
  void markUpTo(String id, int page) {
    final k = byId(id);
    if (k == null || k.finished) return;
    final from = k.today?.fromPage ?? k.fromPage;
    final to = page.clamp(k.fromPage, k.toPage);
    if (to < from) return;
    _markRead([for (var p = from; p <= to; p++) p], only: id);
  }

  void _markRead(List<int> pages, {String? only}) {
    rollDay();
    final now = DateTime.now();
    final key = MushafKhatmaPlanner.dayKey(now);
    final events = <MushafKhatmaEvent>[];
    final started = <MushafKhatma>[];
    final next = [
      for (final k in state)
        if (k.finished || (only != null && k.id != only))
          k
        else
          () {
            final fresh = [
              for (final p in pages)
                if (p >= k.fromPage && p <= k.toPage && !k.read.contains(p)) p,
            ];
            if (fresh.isEmpty) return k;
            final wasDone = MushafKhatmaPlanner.todayDone(k);
            var u = k.copyWith(
              read: {...k.read, ...fresh},
              log: {...k.log, key: (k.log[key] ?? 0) + fresh.length},
            );
            if (u.readCount >= u.totalPages) {
              u = u.copyWith(
                finishedAt: () => now,
                doneDays: {...u.doneDays, key},
              );
              // A continuous khatma starts over with the same settings.
              final next = u.continuous ? _nextRound(u) : null;
              if (next != null) started.add(next);
              events.add(MushafKhatmaFinished(u, next: next));
            } else if (!wasDone && MushafKhatmaPlanner.todayDone(u)) {
              u = u.copyWith(doneDays: {...u.doneDays, key});
              events.add(MushafWirdDone(u));
            }
            return u;
          }(),
    ];
    _commit([
      ...next,
      ...started,
    ], reminders: events.any((e) => e is MushafKhatmaFinished));
    for (final e in events) {
      _events.add(e);
    }
  }

  /// The next khatma of a continuous run, not yet saved.
  MushafKhatma _nextRound(MushafKhatma done) {
    final k = create(
      name: done.name,
      fromPage: done.fromPage,
      toPage: done.toPage,
      days: done.days,
      split: done.split,
      catchUp: done.catchUp,
      reminderMinutes: done.reminderMinutes,
      continuous: true,
      round: done.round + 1,
      commit: false,
    );
    return k;
  }

  void setContinuous(String id, bool value) =>
      _update(id, (k) => k.copyWith(continuous: value));

  void rename(String id, String name) {
    if (name.trim().isEmpty) return;
    _update(id, (k) => k.copyWith(name: name.trim()));
  }

  void setCatchUp(String id, MushafKhatmaCatchUp catchUp) =>
      _update(id, (k) => k.copyWith(catchUp: catchUp));

  void setReminder(String id, int? minutes) {
    _commit([
      for (final k in state)
        k.id == id ? k.copyWith(reminderMinutes: () => minutes) : k,
    ], reminders: true);
  }

  /// Removes a khatma and returns it, for an undo with [restore].
  MushafKhatma? delete(String id) {
    final k = byId(id);
    if (k == null) return null;
    _commit([
      for (final x in state)
        if (x.id != id) x,
    ], reminders: true);
    return k;
  }

  void restore(MushafKhatma k) {
    if (state.any((x) => x.id == k.id)) return;
    _commit([...state, k], reminders: true);
  }

  @override
  void dispose() {
    _dwell?.cancel();
    _events.close();
    super.dispose();
  }
}

final mushafKhatmaProvider =
    StateNotifierProvider<MushafKhatmaNotifier, List<MushafKhatma>>(
      (ref) => MushafKhatmaNotifier(),
    );
