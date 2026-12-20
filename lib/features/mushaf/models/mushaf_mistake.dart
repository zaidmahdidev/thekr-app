import 'package:flutter/foundation.dart';

/// How a teacher marks a mistake in pencil: a line under the word, or a
/// ring around it.
enum MushafPencilShape { underline, ring }

/// What went wrong in a word, as a memorisation teacher notes it.
enum MushafMistakeKind {
  haraka('حركة', MushafPencilShape.underline),
  letter('حرف', MushafPencilShape.underline),
  word('كلمة', MushafPencilShape.underline),
  tajweed('تجويد', MushafPencilShape.underline),
  forgot('نسيان', MushafPencilShape.ring),
  stop('وقف وابتداء', MushafPencilShape.ring);

  const MushafMistakeKind(this.title, this.shape);

  final String title;
  final MushafPencilShape shape;

  static MushafMistakeKind byName(String? name) => values.firstWhere(
    (k) => k.name == name,
    orElse: () => MushafMistakeKind.haraka,
  );
}

/// A mistake marked on one word of a verse.
@immutable
class MushafMistake {
  /// The verse (unique number) and the word's place in it, from 1.
  final int ayahUq;
  final int word;
  final MushafMistakeKind kind;

  /// Times it happened; shown as small tally marks above the word.
  final int count;

  /// What the teacher (or the reader) wrote about it; may be empty.
  final String note;
  final DateTime updatedAt;

  const MushafMistake({
    required this.ayahUq,
    required this.word,
    required this.kind,
    required this.count,
    required this.note,
    required this.updatedAt,
  });

  /// The key of a word in the store.
  static String keyOf(int ayahUq, int word) => '$ayahUq:$word';

  String get key => keyOf(ayahUq, word);

  MushafMistake copyWith({
    MushafMistakeKind? kind,
    int? count,
    String? note,
    DateTime? updatedAt,
  }) => MushafMistake(
    ayahUq: ayahUq,
    word: word,
    kind: kind ?? this.kind,
    count: count ?? this.count,
    note: note ?? this.note,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'uq': ayahUq,
    'w': word,
    'k': kind.name,
    'n': count,
    if (note.isNotEmpty) 'note': note,
    'at': updatedAt.millisecondsSinceEpoch,
  };

  factory MushafMistake.fromJson(Map<String, dynamic> json) => MushafMistake(
    ayahUq: (json['uq'] as num).toInt(),
    word: (json['w'] as num).toInt(),
    kind: MushafMistakeKind.byName(json['k'] as String?),
    count: ((json['n'] as num?)?.toInt() ?? 1).clamp(1, 99),
    note: (json['note'] as String?) ?? '',
    updatedAt: DateTime.fromMillisecondsSinceEpoch(
      (json['at'] as num?)?.toInt() ?? 0,
    ),
  );
}
