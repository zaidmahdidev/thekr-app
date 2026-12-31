import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_collection.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_highlight_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// The user's verse collections, in their display order, kept on the device
/// as JSON.
class MushafCollectionsNotifier extends StateNotifier<List<MushafCollection>> {
  MushafCollectionsNotifier() : super(_read());

  static const _key = 'mushaf.collections';
  static final _random = Random();

  /// «آخر قراءة»: a single moving mark every user has, always first, that
  /// cannot be renamed, recoloured, turned into a set or deleted. The same
  /// id on every device, so a sync never doubles it.
  static const lastReadId = 'last-read';

  static MushafCollection _lastRead({List<MushafCollectionEntry>? entries}) =>
      MushafCollection(
        id: lastReadId,
        name: AppLanguage.l10n.qLastRead,
        colorValue: MushafCollectionColors.green.color.toARGB32(),
        kind: MushafCollectionKind.single,
        entries: entries ?? const [],
        createdAt: DateTime.fromMillisecondsSinceEpoch(0),
        order: 0,
      );

  /// [list] with «آخر قراءة» first, as it must be (its mark is kept).
  static List<MushafCollection> _withLastRead(List<MushafCollection> list) {
    final existing = list.where((c) => c.id == lastReadId).firstOrNull;
    final entries = existing?.entries ?? const <MushafCollectionEntry>[];
    return [
      _lastRead(entries: entries.isEmpty ? null : [entries.last]),
      for (final c in list)
        if (c.id != lastReadId) c,
    ];
  }

  static List<MushafCollection> _read() {
    try {
      final raw = CacheHelper.getData(key: _key);
      if (raw is! String || raw.isEmpty) {
        return List.unmodifiable(_withLastRead(const []));
      }
      final list = [
        for (final e in jsonDecode(raw) as List)
          MushafCollection.fromJson(Map<String, dynamic>.from(e as Map)),
      ]..sort((a, b) => a.order.compareTo(b.order));
      return List.unmodifiable(_withLastRead(list));
    } catch (e) {
      // A broken value must not lock the user out of the reader.
      debugPrint('MushafCollections: unreadable data: $e');
      return List.unmodifiable(_withLastRead(const []));
    }
  }

  /// Sets the new state with `order` matching each position, and saves it.
  void _commit(List<MushafCollection> next) {
    next = _withLastRead(next);
    final ordered = [
      for (var i = 0; i < next.length; i++)
        next[i].order == i ? next[i] : next[i].copyWith(order: i),
    ];
    state = List.unmodifiable(ordered);
    CacheHelper.saveData(
      key: _key,
      value: jsonEncode([for (final c in ordered) c.toJson()]),
    );
  }

  void _update(String id, MushafCollection Function(MushafCollection) f) {
    if (!state.any((c) => c.id == id)) return;
    _commit([for (final c in state) c.id == id ? f(c) : c]);
  }

  MushafCollection? byId(String id) =>
      state.where((c) => c.id == id).firstOrNull;

  MushafCollection create({
    required String name,
    required int colorValue,
    required MushafCollectionKind kind,
  }) {
    final now = DateTime.now();
    final collection = MushafCollection(
      id:
          '${now.microsecondsSinceEpoch.toRadixString(36)}'
          '${_random.nextInt(1 << 20).toRadixString(36)}',
      name: name.trim(),
      colorValue: colorValue,
      kind: kind,
      entries: const [],
      createdAt: now,
      order: state.length,
    );
    _commit([...state, collection]);
    return collection;
  }

  void rename(String id, String name) {
    if (id == lastReadId) return;
    _update(id, (c) => c.copyWith(name: name.trim()));
  }

  void recolor(String id, int colorValue) {
    if (id == lastReadId) return;
    _update(id, (c) => c.copyWith(colorValue: colorValue));
  }

  /// Changes the kind. Turning a set into a single mark keeps only the
  /// newest verse, so callers only allow it for 0-1 verses.
  void setKind(String id, MushafCollectionKind kind) => _update(id, (c) {
    if (c.kind == kind || id == lastReadId) return c;
    final entries = kind == MushafCollectionKind.single && c.entries.length > 1
        ? [c.entries.reduce((a, b) => a.addedAt.isAfter(b.addedAt) ? a : b)]
        : c.entries;
    return c.copyWith(kind: kind, entries: entries);
  });

  /// Removes the collection and returns it (with its index in `order`) so
  /// the caller can offer an undo with [restoreCollection].
  MushafCollection? delete(String id) {
    if (id == lastReadId) return null;
    final removed = byId(id);
    if (removed == null) return null;
    _commit([
      for (final c in state)
        if (c.id != id) c,
    ]);
    return removed;
  }

  /// Puts a deleted collection back at its old position.
  void restoreCollection(MushafCollection collection) {
    if (state.any((c) => c.id == collection.id)) return;
    final next = [...state];
    next.insert(collection.order.clamp(0, next.length), collection);
    _commit(next);
  }

  /// Adds or removes verses.
  ///
  /// Multiple: adds all [ayahUqs] when none of them is in the collection,
  /// otherwise removes every one of them (so a filled chip always clears).
  /// Single: moves the mark to the first verse; tapping the verse that
  /// already holds the mark clears it.
  void toggle(String collectionId, List<int> ayahUqs) {
    if (ayahUqs.isEmpty) return;
    final now = DateTime.now();
    _update(collectionId, (c) {
      if (c.kind == MushafCollectionKind.single) {
        final target = ayahUqs.first;
        if (c.entries.length == 1 && c.entries.first.ayahUq == target) {
          return c.copyWith(entries: const []);
        }
        return c.copyWith(
          entries: [MushafCollectionEntry(ayahUq: target, addedAt: now)],
        );
      }
      final given = ayahUqs.toSet();
      if (c.entries.any((e) => given.contains(e.ayahUq))) {
        return c.copyWith(
          entries: [
            for (final e in c.entries)
              if (!given.contains(e.ayahUq)) e,
          ],
        );
      }
      return c.copyWith(
        entries: [
          ...c.entries,
          for (final uq in given)
            MushafCollectionEntry(ayahUq: uq, addedAt: now),
        ],
      );
    });
  }

  bool contains(String collectionId, int uq) =>
      byId(collectionId)?.contains(uq) ?? false;

  /// Removes the given verses and returns the removed entries, to be handed
  /// back to [restore] for an undo.
  List<MushafCollectionEntry> removeEntries(
    String collectionId,
    List<int> uqs,
  ) {
    final c = byId(collectionId);
    if (c == null) return const [];
    final set = uqs.toSet();
    final removed = [
      for (final e in c.entries)
        if (set.contains(e.ayahUq)) e,
    ];
    if (removed.isEmpty) return const [];
    _update(
      collectionId,
      (c) => c.copyWith(
        entries: [
          for (final e in c.entries)
            if (!set.contains(e.ayahUq)) e,
        ],
      ),
    );
    return removed;
  }

  /// Puts removed entries back with their original dates (undo).
  void restore(String collectionId, List<MushafCollectionEntry> entries) {
    if (entries.isEmpty) return;
    _update(collectionId, (c) {
      if (c.kind == MushafCollectionKind.single) {
        return c.copyWith(entries: [entries.first]);
      }
      final present = c.entries.map((e) => e.ayahUq).toSet();
      final merged = [
        ...c.entries,
        for (final e in entries)
          if (!present.contains(e.ayahUq)) e,
      ]..sort((a, b) => a.addedAt.compareTo(b.addedAt));
      return c.copyWith(entries: merged);
    });
  }

  /// Moves a collection from [oldIndex] to its final position [newIndex]
  /// (as `ReorderableListView.onReorderItem` reports it).
  void reorder(int oldIndex, int newIndex) {
    // «آخر قراءة» stays first: nothing moves it or goes above it.
    if (oldIndex < 1 || oldIndex >= state.length) return;
    final target = newIndex.clamp(1, state.length - 1);
    if (target == oldIndex) return;
    final next = [...state];
    final item = next.removeAt(oldIndex);
    next.insert(target, item);
    _commit(next);
  }
}

final mushafCollectionsProvider =
    StateNotifierProvider<MushafCollectionsNotifier, List<MushafCollection>>(
      (ref) => MushafCollectionsNotifier(),
    );

/// The user's verse notes by verse, kept on the device as JSON.
class MushafNotesNotifier extends StateNotifier<Map<int, MushafNote>> {
  MushafNotesNotifier() : super(_read());

  static const _key = 'mushaf.notes';

  static Map<int, MushafNote> _read() {
    try {
      final raw = CacheHelper.getData(key: _key);
      if (raw is! String || raw.isEmpty) return const {};
      final notes = [
        for (final e in jsonDecode(raw) as List)
          MushafNote.fromJson(Map<String, dynamic>.from(e as Map)),
      ];
      return Map.unmodifiable({for (final n in notes) n.ayahUq: n});
    } catch (e) {
      debugPrint('MushafNotes: unreadable data: $e');
      return const {};
    }
  }

  void _commit(Map<int, MushafNote> next) {
    state = Map.unmodifiable(next);
    CacheHelper.saveData(
      key: _key,
      value: jsonEncode([for (final n in next.values) n.toJson()]),
    );
  }

  /// Saves the note of [uq]; empty text deletes it. Unchanged text keeps
  /// the old date, so opening and closing the editor does not reorder notes.
  void setNote(int uq, String text) {
    final clean = text.trim();
    if (clean.isEmpty) {
      deleteNote(uq);
      return;
    }
    if (state[uq]?.text == clean) return;
    _commit({
      ...state,
      uq: MushafNote(ayahUq: uq, text: clean, updatedAt: DateTime.now()),
    });
  }

  /// Deletes the note and returns it, for an undo with [restoreNote].
  MushafNote? deleteNote(int uq) {
    final note = state[uq];
    if (note == null) return null;
    _commit({...state}..remove(uq));
    return note;
  }

  void restoreNote(MushafNote note) => _commit({...state, note.ayahUq: note});
}

final mushafNotesProvider =
    StateNotifierProvider<MushafNotesNotifier, Map<int, MushafNote>>(
      (ref) => MushafNotesNotifier(),
    );

/// Keeps the page tints in step with the collections: every saved verse is
/// painted in its collection colour (a later collection wins for a verse in
/// several). Watch it once from the reader screen.
final mushafMarksSyncProvider = Provider<void>((ref) {
  void push(List<MushafCollection> collections) {
    final marks = <int, Color>{};
    for (final c in collections) {
      for (final e in c.entries) {
        marks[e.ayahUq] = c.color;
      }
    }
    ref.read(mushafHighlightProvider.notifier).setMarks(marks);
  }

  ref.listen<List<MushafCollection>>(
    mushafCollectionsProvider,
    (_, next) => push(next),
  );
  // Riverpod forbids changing another provider while this one builds (and
  // it builds inside a widget build), so the first push waits a microtask.
  scheduleMicrotask(() => push(ref.read(mushafCollectionsProvider)));
});
