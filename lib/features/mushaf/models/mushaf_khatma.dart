import 'package:flutter/foundation.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// How a khatma's daily portions are cut.
enum MushafKhatmaSplit {
  /// The same number of pages each day.
  pages,

  /// Each day ends where a hizb quarter ends, so a portion never stops in
  /// the middle of a passage.
  quarters;

  String get title => switch (this) {
    pages => AppLanguage.l10n.khatmaSplitPages,
    quarters => AppLanguage.l10n.khatmaSplitQuarters,
  };

  String get description => switch (this) {
    pages => AppLanguage.l10n.khatmaSplitPagesHint,
    quarters => AppLanguage.l10n.khatmaSplitQuartersHint,
  };
}

/// What happens to the plan after a day without reading.
enum MushafKhatmaCatchUp {
  /// The rest is spread over the days left: the end date holds.
  redistribute,

  /// The daily portion stays the same: the end date moves.
  extend;

  String get title => switch (this) {
    redistribute => AppLanguage.l10n.khatmaCatchUpRedistribute,
    extend => AppLanguage.l10n.khatmaCatchUpExtend,
  };

  String get description => switch (this) {
    redistribute => AppLanguage.l10n.khatmaCatchUpRedistributeHint,
    extend => AppLanguage.l10n.khatmaCatchUpExtendHint,
  };
}

/// Today's portion of a khatma, fixed when the day starts so it does not
/// move while the user reads.
@immutable
class MushafKhatmaToday {
  /// `yyyy-mm-dd` of the day it was set for.
  final String day;
  final int fromPage;
  final int toPage;

  const MushafKhatmaToday({
    required this.day,
    required this.fromPage,
    required this.toPage,
  });

  int get pageCount => toPage - fromPage + 1;

  Map<String, dynamic> toJson() => {'day': day, 'from': fromPage, 'to': toPage};

  static MushafKhatmaToday? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final day = raw['day'];
    final from = raw['from'];
    final to = raw['to'];
    if (day is! String || from is! num || to is! num) return null;
    return MushafKhatmaToday(
      day: day,
      fromPage: from.toInt(),
      toPage: to.toInt(),
    );
  }
}

/// A plan to read the Mushaf (or part of it) through in a number of days,
/// with what has been read so far.
@immutable
class MushafKhatma {
  final String id;
  final String name;

  /// Pages of the Mushaf it covers, inclusive.
  final int fromPage;
  final int toPage;

  /// First day of the plan, local midnight.
  final DateTime startDate;

  /// Days planned at the start.
  final int days;
  final MushafKhatmaSplit split;
  final MushafKhatmaCatchUp catchUp;

  /// Pages read, whatever their order.
  final Set<int> read;

  /// `yyyy-mm-dd` -> pages read that day (for the calendar and the streak).
  final Map<String, int> log;

  /// Days whose whole portion was read.
  final Set<String> doneDays;
  final MushafKhatmaToday? today;

  /// Daily reminder, in minutes after midnight; null for none.
  final int? reminderMinutes;

  /// When read through, the next khatma starts by itself with the same
  /// settings.
  final bool continuous;

  /// Which khatma of a continuous run this is (1 for the first).
  final int round;

  /// Id of its reminder in the notification system (one per khatma).
  final int notificationId;
  final DateTime createdAt;
  final DateTime? finishedAt;

  const MushafKhatma({
    required this.id,
    required this.name,
    required this.fromPage,
    required this.toPage,
    required this.startDate,
    required this.days,
    required this.split,
    required this.catchUp,
    required this.read,
    required this.log,
    required this.doneDays,
    required this.today,
    required this.reminderMinutes,
    this.continuous = false,
    this.round = 1,
    required this.notificationId,
    required this.createdAt,
    required this.finishedAt,
  });

  int get totalPages => toPage - fromPage + 1;
  int get readCount => read.length;
  bool get finished => finishedAt != null;
  double get progress => totalPages == 0 ? 0 : readCount / totalPages;

  MushafKhatma copyWith({
    String? name,
    MushafKhatmaSplit? split,
    MushafKhatmaCatchUp? catchUp,
    Set<int>? read,
    Map<String, int>? log,
    Set<String>? doneDays,
    MushafKhatmaToday? Function()? today,
    int? Function()? reminderMinutes,
    bool? continuous,
    DateTime? Function()? finishedAt,
  }) => MushafKhatma(
    id: id,
    name: name ?? this.name,
    fromPage: fromPage,
    toPage: toPage,
    startDate: startDate,
    days: days,
    split: split ?? this.split,
    catchUp: catchUp ?? this.catchUp,
    read: read ?? this.read,
    log: log ?? this.log,
    doneDays: doneDays ?? this.doneDays,
    today: today == null ? this.today : today(),
    reminderMinutes: reminderMinutes == null
        ? this.reminderMinutes
        : reminderMinutes(),
    continuous: continuous ?? this.continuous,
    round: round,
    notificationId: notificationId,
    createdAt: createdAt,
    finishedAt: finishedAt == null ? this.finishedAt : finishedAt(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'from': fromPage,
    'to': toPage,
    'start': startDate.millisecondsSinceEpoch,
    'days': days,
    'split': split.name,
    'catchUp': catchUp.name,
    'read': read.toList()..sort(),
    'log': log,
    'done': doneDays.toList()..sort(),
    'today': today?.toJson(),
    'reminder': reminderMinutes,
    'continuous': continuous,
    'round': round,
    'nid': notificationId,
    'created': createdAt.millisecondsSinceEpoch,
    'finished': finishedAt?.millisecondsSinceEpoch,
  };

  factory MushafKhatma.fromJson(Map<String, dynamic> j) {
    DateTime at(Object? v) =>
        DateTime.fromMillisecondsSinceEpoch((v as num?)?.toInt() ?? 0);
    return MushafKhatma(
      id: j['id'] as String,
      name: (j['name'] as String?) ?? '',
      fromPage: (j['from'] as num).toInt(),
      toPage: (j['to'] as num).toInt(),
      startDate: at(j['start']),
      days: (j['days'] as num?)?.toInt() ?? 30,
      split: MushafKhatmaSplit.values.firstWhere(
        (s) => s.name == j['split'],
        orElse: () => MushafKhatmaSplit.pages,
      ),
      catchUp: MushafKhatmaCatchUp.values.firstWhere(
        (c) => c.name == j['catchUp'],
        orElse: () => MushafKhatmaCatchUp.redistribute,
      ),
      read: {
        for (final p in (j['read'] as List? ?? const [])) (p as num).toInt(),
      },
      log: {
        for (final e in ((j['log'] as Map?) ?? const {}).entries)
          e.key.toString(): (e.value as num).toInt(),
      },
      doneDays: {
        for (final d in (j['done'] as List? ?? const [])) d.toString(),
      },
      today: MushafKhatmaToday.fromJson(j['today']),
      reminderMinutes: (j['reminder'] as num?)?.toInt(),
      continuous: j['continuous'] == true,
      round: (j['round'] as num?)?.toInt() ?? 1,
      notificationId: (j['nid'] as num?)?.toInt() ?? 200,
      createdAt: at(j['created']),
      finishedAt: j['finished'] == null ? null : at(j['finished']),
    );
  }
}
