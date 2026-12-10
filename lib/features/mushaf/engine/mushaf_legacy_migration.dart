import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_collection.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_legacy_library.dart';
import 'package:thekr_app/features/sync/models/sync_snapshot.dart';

/// Brings what users kept in the previous Quran reader into this one, so
/// nobody loses anything with the update:
///
/// - the last page: both readers use the same key, `pageNumber`, so there
///   is nothing to move (and an older app version on another device keeps
///   understanding it);
/// - the reading theme, once, when this reader has none yet;
/// - the bookmarks. The previous reader kept them inside quran_library, in
///   colour groups, and the account backup still carries them in its
///   `bookmarks` field. Each colour becomes a collection here. Every
///   bookmark is moved once (its key is remembered), so this runs safely at
///   every start and after every sync, and picks up bookmarks that arrive
///   later from a device still on the old version. The originals are left
///   where they are, so that device keeps them.
class MushafLegacyMigration {
  MushafLegacyMigration._();

  static const _oldThemeKey = 'quranReadingTheme';
  static const _themeKey = 'mushaf.theme';
  static const _collectionsKey = 'mushaf.collections';

  /// Keys of the bookmarks already moved (`SyncBookmark.key`).
  static const _movedKey = 'mushaf.legacy.movedBookmarks';

  /// Colour code of an old bookmark group -> id of its collection here.
  static const _groupsKey = 'mushaf.legacy.collections';

  /// How many of the previous reader's bookmarks were brought over.
  static int get movedCount =>
      (CacheHelper.getData(key: _movedKey) as List?)?.length ?? 0;

  /// Runs every step. Never throws: a failure must not stop the app.
  static Future<void> run() async {
    try {
      await _theme();
      await _bookmarks(MushafLegacyLibrary.bookmarksForSync());
    } catch (e, st) {
      debugPrint('MushafLegacyMigration failed: $e\n$st');
    }
  }

  /// Old order: light, dark, sepia, green, blueGrey.
  static const _themes = [
    MushafTheme.cream,
    MushafTheme.dark,
    MushafTheme.sepia,
    MushafTheme.green,
    MushafTheme.midnight,
  ];

  static Future<void> _theme() async {
    if (CacheHelper.getData(key: _themeKey) != null) return;
    final old = CacheHelper.getData(key: _oldThemeKey);
    if (old is! int || old < 0 || old >= _themes.length) return;
    await CacheHelper.saveData(key: _themeKey, value: _themes[old].index);
  }

  /// The previous reader's three colours, and the name and colour each
  /// takes here. Any other colour goes to the blue group.
  static final _colourGroups = <int, (String, MushafCollectionColor)>{
    0xAAFFD354: ('العلامات الصفراء', MushafCollectionColors.orange),
    0xAAF36077: ('العلامات الحمراء', MushafCollectionColors.red),
    0xAA00CD00: ('العلامات الخضراء', MushafCollectionColors.green),
  };
  static const _otherGroup = ('علاماتي', MushafCollectionColors.blue);

  static Future<void> _bookmarks(List<SyncBookmark> old) async {
    final moved = {
      ...?(CacheHelper.getData(key: _movedKey) as List?)?.map(
        (e) => e.toString(),
      ),
    };
    final waiting = [
      for (final b in old)
        if (!moved.contains(b.key) && _uqOf(b) != null) b,
    ]..sort((a, b) => a.id.compareTo(b.id));
    if (waiting.isEmpty) return;

    final collections = _readCollections();
    final groups = <String, String>{
      ...?(jsonDecode(CacheHelper.getData(key: _groupsKey)?.toString() ?? '{}')
              as Map?)
          ?.map((k, v) => MapEntry(k.toString(), v.toString())),
    };

    for (final b in waiting) {
      final (name, colour) = _colourGroups[b.colorCode] ?? _otherGroup;
      final groupKey =
          '${_colourGroups.containsKey(b.colorCode) ? b.colorCode : 0}';
      var index = collections.indexWhere((c) => c.id == groups[groupKey]);
      if (index < 0) {
        final now = DateTime.now();
        final collection = MushafCollection(
          id: 'legacy-$groupKey-${now.microsecondsSinceEpoch.toRadixString(36)}',
          name: name,
          colorValue: colour.color.toARGB32(),
          kind: MushafCollectionKind.multiple,
          entries: const [],
          createdAt: now,
          order: collections.length,
        );
        collections.add(collection);
        groups[groupKey] = collection.id;
        index = collections.length - 1;
      }
      final uq = _uqOf(b)!;
      final c = collections[index];
      if (!c.contains(uq)) {
        // The old bookmark id is the time it was made.
        final at = b.id > 0
            ? DateTime.fromMillisecondsSinceEpoch(b.id)
            : DateTime.now();
        collections[index] = c.copyWith(
          entries: [
            ...c.entries,
            MushafCollectionEntry(ayahUq: uq, addedAt: at),
          ],
        );
      }
      moved.add(b.key);
    }

    await CacheHelper.saveData(
      key: _collectionsKey,
      value: jsonEncode([for (final c in collections) c.toJson()]),
    );
    await CacheHelper.saveData(key: _groupsKey, value: jsonEncode(groups));
    await CacheHelper.saveData(key: _movedKey, value: moved.toList());
  }

  /// The verse of an old bookmark: its verse id (the same unique number as
  /// here), or the first verse of its page for one saved without it.
  static int? _uqOf(SyncBookmark b) {
    if (b.ayahId > 0 && b.ayahId <= 6236) return b.ayahId;
    if (b.page >= 1 && b.page <= MushafEngine.pageCount) {
      return MushafEngine.firstAyahOfPage(b.page)?.uq;
    }
    return null;
  }

  static List<MushafCollection> _readCollections() {
    try {
      final raw = CacheHelper.getData(key: _collectionsKey);
      if (raw is! String || raw.isEmpty) return [];
      return [
        for (final e in jsonDecode(raw) as List)
          MushafCollection.fromJson(Map<String, dynamic>.from(e as Map)),
      ]..sort((a, b) => a.order.compareTo(b.order));
    } catch (_) {
      // Unreadable: leave it, rather than overwrite the user's collections.
      rethrow;
    }
  }
}
