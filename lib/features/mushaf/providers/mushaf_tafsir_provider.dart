import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tafsir_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_provider_cache.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// Every tafsir book, with whether it is on the device. Refreshed after a
/// download.
final mushafTafsirSourcesProvider = StateProvider<List<MushafTafsirSource>>(
  (ref) => MushafTafsirEngine.sources(),
);

/// The books the reader shows, in the user's order (ids). Al-Sa'di, which
/// ships with the app, is on by default.
class MushafShelfNotifier extends StateNotifier<List<String>> {
  MushafShelfNotifier() : super(_read()) {
    // Books that arrived with an update go on the shelf once, after the
    // book before them (a reader who then removes one keeps it removed).
    _addOnce(_sirajKey, MushafTafsirEngine.siraj.id, after: 'saadi.json.gz');
    _addOnce(
      _asbabKey,
      MushafTafsirEngine.asbab.id,
      after: MushafTafsirEngine.siraj.id,
    );
  }

  void _addOnce(String flag, String id, {required String after}) {
    if (CacheHelper.getData(key: flag) == true) return;
    CacheHelper.saveData(key: flag, value: true);
    if (state.contains(id)) return;
    final at = state.indexOf(after);
    state = [...state]..insert(at + 1, id);
    _save();
  }

  static const _key = 'mushaf.tafsir.shelf';
  static const _sirajKey = 'mushaf.tafsir.sirajAdded';
  static const _asbabKey = 'mushaf.tafsir.asbabAdded';

  static List<String> _read() {
    try {
      final raw = CacheHelper.getData(key: _key);
      if (raw is String) {
        return List<String>.from(json.decode(raw) as List);
      }
    } catch (_) {}
    return const ['saadi.json.gz'];
  }

  void _save() => CacheHelper.saveData(key: _key, value: json.encode(state));

  bool isOn(String id) => state.contains(id);

  void toggle(String id) {
    state = isOn(id) ? ([...state]..remove(id)) : [...state, id];
    _save();
  }

  void add(String id) {
    if (isOn(id)) return;
    state = [...state, id];
    _save();
  }

  /// [newIndex] is the final position.
  void reorder(int oldIndex, int newIndex) {
    final list = [...state];
    final item = list.removeAt(oldIndex);
    list.insert(newIndex.clamp(0, list.length), item);
    state = list;
    _save();
  }
}

final mushafShelfProvider =
    StateNotifierProvider<MushafShelfNotifier, List<String>>(
      (ref) => MushafShelfNotifier(),
    );

/// The books shown, as sources, in shelf order (only downloaded ones).
final mushafShelfSourcesProvider = Provider<List<MushafTafsirSource>>((ref) {
  final shelf = ref.watch(mushafShelfProvider);
  final sources = {
    for (final s in ref.watch(mushafTafsirSourcesProvider)) s.id: s,
  };
  return [
    for (final id in shelf)
      if (sources[id]?.isDownloaded ?? false) sources[id]!,
  ];
});

typedef MushafTafsirKey = ({MushafTafsirSource source, int surah, int ayah});

/// Tafsir of one verse in one book.
final mushafTafsirTextProvider = FutureProvider.autoDispose
    .family<String?, MushafTafsirKey>((ref, key) {
      ref.cacheFor(const Duration(minutes: 5));
      return MushafTafsirEngine.textOf(
        key.source,
        surah: key.surah,
        ayah: key.ayah,
      );
    });

/// The verses a book explains together with this one (one commentary for a
/// passage): `from == to` for a verse explained alone.
final mushafTafsirSpanProvider = FutureProvider.autoDispose
    .family<({int from, int to}), MushafTafsirKey>((ref, key) {
      ref.cacheFor(const Duration(minutes: 5));
      return MushafTafsirEngine.spanOf(
        key.source,
        surah: key.surah,
        ayah: key.ayah,
      );
    });

/// The label for a commentary shared by [span]: «تفسير الآيات ٢–٣ معًا».
String? mushafTafsirSpanLabel(({int from, int to})? span) {
  if (span == null || span.from == span.to) return null;
  return AppLanguage.l10n.tafsirSpan(AppDigits.of(span.from), AppDigits.of(span.to));
}

/// Download progress (0..1) of the books being downloaded, by id.
final mushafTafsirDownloadsProvider = StateProvider<Map<String, double>>(
  (ref) => const {},
);

/// Downloads a tafsir book. It runs on the app's [container], not a
/// widget's ref: the library sheet may close before it ends.
Future<bool> downloadMushafTafsir(
  ProviderContainer container,
  MushafTafsirSource source,
) async {
  final downloads = container.read(mushafTafsirDownloadsProvider.notifier);
  downloads.state = {...downloads.state, source.id: 0};
  final ok = await MushafTafsirEngine.download(
    source,
    onProgress: (v) => downloads.state = {...downloads.state, source.id: v},
  );
  downloads.state = {...downloads.state}..remove(source.id);
  container.read(mushafTafsirSourcesProvider.notifier).state =
      MushafTafsirEngine.sources();
  if (ok) container.read(mushafShelfProvider.notifier).add(source.id);
  return ok;
}

/// The reasons of revelation show their chains of narrators (off by
/// default: the narrations read on their own; kept).
class MushafChainsNotifier extends StateNotifier<bool> {
  MushafChainsNotifier() : super(CacheHelper.getData(key: _key) == true);

  static const _key = 'mushaf.asbab.chains';

  void toggle() {
    state = !state;
    CacheHelper.saveData(key: _key, value: state);
  }
}

final mushafShowChainsProvider =
    StateNotifierProvider<MushafChainsNotifier, bool>(
      (ref) => MushafChainsNotifier(),
    );

/// Text sizes of the tafsir reader.
class MushafTafsirFonts {
  final double quran;
  final double tafsir;

  const MushafTafsirFonts({this.quran = 26, this.tafsir = 17});
}

class MushafTafsirFontsNotifier extends StateNotifier<MushafTafsirFonts> {
  MushafTafsirFontsNotifier() : super(_read());

  static const _quranKey = 'mushaf.tafsir.quranSize';
  static const _tafsirKey = 'mushaf.tafsir.textSize';

  static MushafTafsirFonts _read() {
    final q = CacheHelper.getData(key: _quranKey);
    final t = CacheHelper.getData(key: _tafsirKey);
    return MushafTafsirFonts(
      quran: q is double ? q : 26,
      tafsir: t is double ? t : 17,
    );
  }

  /// Back to the default sizes.
  void reset() {
    state = const MushafTafsirFonts();
    CacheHelper.removeData(key: _quranKey);
    CacheHelper.removeData(key: _tafsirKey);
  }

  void setQuran(double v) {
    state = MushafTafsirFonts(quran: v, tafsir: state.tafsir);
    CacheHelper.saveData(key: _quranKey, value: v);
  }

  void setTafsir(double v) {
    state = MushafTafsirFonts(quran: state.quran, tafsir: v);
    CacheHelper.saveData(key: _tafsirKey, value: v);
  }
}

final mushafTafsirFontsProvider =
    StateNotifierProvider<MushafTafsirFontsNotifier, MushafTafsirFonts>(
      (ref) => MushafTafsirFontsNotifier(),
    );

/// The book list mode shows under each verse: the user's choice
/// (`mushaf.listTafsir`, or [mushafListTafsirOff] for none), else the first
/// book on the shelf, else al-Sa'di, which ships with the app. So the
/// «verses with tafsir» view always has a tafsir unless the user turns it
/// off there.
const mushafListTafsirOff = 'none';

final mushafListTafsirChoiceProvider = StateProvider<String?>((ref) {
  final saved = CacheHelper.getData(key: 'mushaf.listTafsir');
  return saved is String ? saved : null;
});

void setMushafListTafsir(WidgetRef ref, String id) {
  ref.read(mushafListTafsirChoiceProvider.notifier).state = id;
  CacheHelper.saveData(key: 'mushaf.listTafsir', value: id);
}

final mushafListTafsirProvider = Provider<MushafTafsirSource?>((ref) {
  final choice = ref.watch(mushafListTafsirChoiceProvider);
  if (choice == mushafListTafsirOff) return null;
  final sources = ref.watch(mushafTafsirSourcesProvider);
  final chosen = sources.where((s) => s.id == choice && s.isDownloaded);
  if (chosen.isNotEmpty) return chosen.first;
  final shelf = ref.watch(mushafShelfSourcesProvider);
  if (shelf.isNotEmpty) return shelf.first;
  return sources.where((s) => s.isBundled).firstOrNull;
});

/// The book open in the tafsir reader (`mushaf.tafsirBook`), kept from
/// verse to verse: the user's pick if still on the device, else the
/// shelf's first, else al-Sa'di, which ships with the app.
final mushafTafsirReaderChoiceProvider = StateProvider<String?>((ref) {
  final saved = CacheHelper.getData(key: 'mushaf.tafsirBook');
  return saved is String ? saved : null;
});

void setMushafTafsirReaderBook(WidgetRef ref, String id) {
  ref.read(mushafTafsirReaderChoiceProvider.notifier).state = id;
  CacheHelper.saveData(key: 'mushaf.tafsirBook', value: id);
}

/// The books the reader offers as tabs: the shelf, or al-Sa'di alone when
/// the shelf is empty.
final mushafTafsirReaderBooksProvider = Provider<List<MushafTafsirSource>>((
  ref,
) {
  final shelf = ref.watch(mushafShelfSourcesProvider);
  if (shelf.isNotEmpty) return shelf;
  final bundled = ref
      .watch(mushafTafsirSourcesProvider)
      .where((s) => s.isBundled);
  return bundled.toList();
});

final mushafTafsirReaderBookProvider = Provider<MushafTafsirSource?>((ref) {
  final books = ref.watch(mushafTafsirReaderBooksProvider);
  final choice = ref.watch(mushafTafsirReaderChoiceProvider);
  return books.where((b) => b.id == choice).firstOrNull ?? books.firstOrNull;
});
