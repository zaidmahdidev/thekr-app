import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_mistake.dart';

/// The mistakes marked on words, as a memorisation teacher marks them in
/// pencil, by word ([MushafMistake.keyOf]). Kept with the reader's settings
/// (and so in backups).
class MushafMistakesNotifier extends StateNotifier<Map<String, MushafMistake>> {
  MushafMistakesNotifier() : super(_read());

  static const _key = 'mushaf.mistakes';

  static Map<String, MushafMistake> _read() {
    try {
      final raw = CacheHelper.getData(key: _key);
      if (raw is! String || raw.isEmpty) return const {};
      final list = [
        for (final e in jsonDecode(raw) as List)
          MushafMistake.fromJson(Map<String, dynamic>.from(e as Map)),
      ];
      return Map.unmodifiable({for (final m in list) m.key: m});
    } catch (e) {
      debugPrint('MushafMistakes: unreadable data: $e');
      return const {};
    }
  }

  void _commit(Map<String, MushafMistake> next) {
    state = Map.unmodifiable(next);
    CacheHelper.saveData(
      key: _key,
      value: jsonEncode([for (final m in next.values) m.toJson()]),
    );
  }

  /// Marks the word, or changes its mark.
  void save(MushafMistake mistake) => _commit({...state, mistake.key: mistake});

  /// Erases the mark of one word; returns it (for undo).
  MushafMistake? remove(int ayahUq, int word) {
    final key = MushafMistake.keyOf(ayahUq, word);
    final removed = state[key];
    if (removed == null) return null;
    _commit({...state}..remove(key));
    return removed;
  }

  /// Erases every mark of a verse; returns them (for undo).
  List<MushafMistake> removeVerse(int ayahUq) {
    final removed = [
      for (final m in state.values)
        if (m.ayahUq == ayahUq) m,
    ];
    if (removed.isEmpty) return removed;
    _commit({
      for (final e in state.entries)
        if (e.value.ayahUq != ayahUq) e.key: e.value,
    });
    return removed;
  }

  void restore(List<MushafMistake> mistakes) =>
      _commit({...state, for (final m in mistakes) m.key: m});
}

final mushafMistakesProvider =
    StateNotifierProvider<MushafMistakesNotifier, Map<String, MushafMistake>>(
      (ref) => MushafMistakesNotifier(),
    );

/// Whether the pencil marks show on the pages (they can be hidden for plain
/// reading and shown again for revision).
class MushafShowMistakesNotifier extends StateNotifier<bool> {
  MushafShowMistakesNotifier() : super(CacheHelper.getData(key: _key) != false);

  static const _key = 'mushaf.showMistakes';

  void set(bool value) {
    state = value;
    CacheHelper.saveData(key: _key, value: value);
  }
}

final mushafShowMistakesProvider =
    StateNotifierProvider<MushafShowMistakesNotifier, bool>(
      (ref) => MushafShowMistakesNotifier(),
    );

/// The marks shown on the pages: none while hidden.
final mushafVisibleMistakesProvider = Provider<Map<String, MushafMistake>>(
  (ref) => ref.watch(mushafShowMistakesProvider)
      ? ref.watch(mushafMistakesProvider)
      : const {},
);
