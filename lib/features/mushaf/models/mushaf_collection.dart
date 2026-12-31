import 'package:flutter/material.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// How a collection holds its verses.
enum MushafCollectionKind {
  /// A set of many verses (tadabbur, memorising, a theme...).
  multiple,

  /// One moving position: adding a verse moves the mark to it.
  single;

  String get title => switch (this) {
    multiple => AppLanguage.l10n.collectionKindMultiple,
    single => AppLanguage.l10n.collectionKindSingle,
  };

  String get description => switch (this) {
    multiple => AppLanguage.l10n.collectionKindMultipleHint,
    single => AppLanguage.l10n.collectionKindSingleHint,
  };
}

/// One of the colours a collection can take, with its name.
@immutable
class MushafCollectionColor {
  final Color color;
  final String Function() _name;
  const MushafCollectionColor(this.color, this._name);

  /// The colour's name in the app's language.
  String get name => _name();
}

/// The fixed colour tokens of collections.
///
/// Kept here, like `MushafPalette`, so the bookmarks look the same in every
/// reader theme and the page tint (drawn with alpha) stays readable.
class MushafCollectionColors {
  MushafCollectionColors._();

  static const blue = MushafCollectionColor(Color(0xFF3D7BD9), _blueName);
  static const orange = MushafCollectionColor(Color(0xFFE8892B), _orangeName);
  static const grey = MushafCollectionColor(Color(0xFF8A9099), _greyName);
  static const red = MushafCollectionColor(Color(0xFFD9534F), _redName);
  static const green = MushafCollectionColor(Color(0xFF3E9B5C), _greenName);

  static String _blueName() => AppLanguage.l10n.colorBlue;
  static String _orangeName() => AppLanguage.l10n.colorOrange;
  static String _greyName() => AppLanguage.l10n.colorGrey;
  static String _redName() => AppLanguage.l10n.colorRed;
  static String _greenName() => AppLanguage.l10n.colorGreen;

  static const List<MushafCollectionColor> all = [
    blue,
    orange,
    grey,
    red,
    green,
  ];

  /// The token of [value], or the first one for an unknown value.
  static MushafCollectionColor of(int value) => all.firstWhere(
    (c) => c.color.toARGB32() == value,
    orElse: () => all.first,
  );
}

/// One verse saved in a collection.
@immutable
class MushafCollectionEntry {
  final int ayahUq;
  final DateTime addedAt;

  const MushafCollectionEntry({required this.ayahUq, required this.addedAt});

  Map<String, dynamic> toJson() => {
    'uq': ayahUq,
    'at': addedAt.millisecondsSinceEpoch,
  };

  factory MushafCollectionEntry.fromJson(Map<String, dynamic> json) =>
      MushafCollectionEntry(
        ayahUq: (json['uq'] as num).toInt(),
        addedAt: DateTime.fromMillisecondsSinceEpoch(
          (json['at'] as num?)?.toInt() ?? 0,
        ),
      );
}

/// A user category of verses (a bookmark set or a single moving bookmark).
@immutable
class MushafCollection {
  final String id;
  final String name;
  final int colorValue;
  final MushafCollectionKind kind;

  /// Saved verses, in the order they were added.
  final List<MushafCollectionEntry> entries;
  final DateTime createdAt;

  /// Position in the user's list.
  final int order;

  const MushafCollection({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.kind,
    required this.entries,
    required this.createdAt,
    required this.order,
  });

  Color get color => Color(colorValue);

  bool contains(int uq) => entries.any((e) => e.ayahUq == uq);

  MushafCollection copyWith({
    String? name,
    int? colorValue,
    MushafCollectionKind? kind,
    List<MushafCollectionEntry>? entries,
    int? order,
  }) => MushafCollection(
    id: id,
    name: name ?? this.name,
    colorValue: colorValue ?? this.colorValue,
    kind: kind ?? this.kind,
    entries: entries ?? this.entries,
    createdAt: createdAt,
    order: order ?? this.order,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'color': colorValue,
    'kind': kind.name,
    'entries': [for (final e in entries) e.toJson()],
    'createdAt': createdAt.millisecondsSinceEpoch,
    'order': order,
  };

  factory MushafCollection.fromJson(Map<String, dynamic> json) =>
      MushafCollection(
        id: json['id'] as String,
        name: (json['name'] as String?) ?? '',
        colorValue:
            (json['color'] as num?)?.toInt() ??
            MushafCollectionColors.green.color.toARGB32(),
        kind: MushafCollectionKind.values.firstWhere(
          (k) => k.name == json['kind'],
          orElse: () => MushafCollectionKind.multiple,
        ),
        entries: [
          for (final e in (json['entries'] as List? ?? const []))
            MushafCollectionEntry.fromJson(Map<String, dynamic>.from(e as Map)),
        ],
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          (json['createdAt'] as num?)?.toInt() ?? 0,
        ),
        order: (json['order'] as num?)?.toInt() ?? 0,
      );
}

/// A free note the user attached to a verse.
@immutable
class MushafNote {
  final int ayahUq;
  final String text;
  final DateTime updatedAt;

  const MushafNote({
    required this.ayahUq,
    required this.text,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'uq': ayahUq,
    'text': text,
    'at': updatedAt.millisecondsSinceEpoch,
  };

  factory MushafNote.fromJson(Map<String, dynamic> json) => MushafNote(
    ayahUq: (json['uq'] as num).toInt(),
    text: (json['text'] as String?) ?? '',
    updatedAt: DateTime.fromMillisecondsSinceEpoch(
      (json['at'] as num?)?.toInt() ?? 0,
    ),
  );
}
