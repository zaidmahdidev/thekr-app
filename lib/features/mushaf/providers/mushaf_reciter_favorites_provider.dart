import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/services/cache_helper.dart';

/// The reciters the user starred, in the order starred; they lead the
/// reciter list. Kept with the reader's settings (and so in backups).
class MushafReciterFavoritesNotifier extends StateNotifier<List<String>> {
  MushafReciterFavoritesNotifier() : super(_read());

  static const _key = 'mushaf.favoriteReciters';

  static List<String> _read() {
    try {
      final raw = CacheHelper.getData(key: _key);
      if (raw is String) return List<String>.from(json.decode(raw) as List);
    } catch (_) {}
    return const [];
  }

  bool isFavorite(String id) => state.contains(id);

  void toggle(String id) {
    state = isFavorite(id) ? ([...state]..remove(id)) : [...state, id];
    CacheHelper.saveData(key: _key, value: json.encode(state));
  }
}

final mushafReciterFavoritesProvider =
    StateNotifierProvider<MushafReciterFavoritesNotifier, List<String>>(
      (ref) => MushafReciterFavoritesNotifier(),
    );
