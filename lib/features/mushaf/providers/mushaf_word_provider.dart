import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_word_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_provider_cache.dart';

/// The words of a verse (with the page font of each), for the verse sheet.
final mushafSheetWordsProvider = FutureProvider.autoDispose
    .family<List<MushafSheetWord>, MushafAyah>((ref, ayah) {
      ref.cacheFor(const Duration(minutes: 5));
      return MushafWordEngine.ayahWords(ayah);
    });

/// Kind of word information the sheet shows; remembered between verses.
final mushafWordKindProvider = StateProvider<MushafWordInfoKind>((ref) {
  final saved = CacheHelper.getData(key: 'mushaf.wordKind');
  return saved is int && saved >= 0 && saved < MushafWordInfoKind.values.length
      ? MushafWordInfoKind.values[saved]
      : MushafWordInfoKind.meaning;
});

typedef MushafWordKey = ({
  MushafWordInfoKind kind,
  int surah,
  int ayah,
  int word,
});

/// Information on one word. Null when the data is not downloaded or the word
/// has no entry.
final mushafWordInfoProvider = FutureProvider.autoDispose
    .family<MushafWordInfo?, MushafWordKey>((ref, key) {
      if (!MushafWordEngine.isDownloaded(key.kind)) return null;
      return MushafWordEngine.info(
        key.kind,
        surah: key.surah,
        ayah: key.ayah,
        word: key.word,
      );
    });

/// Download progress (0..1) of each kind being downloaded.
final mushafWordDownloadProvider =
    StateProvider<Map<MushafWordInfoKind, double>>((ref) => const {});

/// Downloads one kind of word information. It runs on the app's
/// [container], not a widget's ref: the sheet that started it may close
/// before it ends.
Future<bool> downloadMushafWordKind(
  ProviderContainer container,
  MushafWordInfoKind kind,
) async {
  final progress = container.read(mushafWordDownloadProvider.notifier);
  progress.state = {...progress.state, kind: 0};
  final ok = await MushafWordEngine.download(
    kind,
    onProgress: (p) => progress.state = {...progress.state, kind: p},
  );
  progress.state = {...progress.state}..remove(kind);
  container.invalidate(mushafWordInfoProvider);
  return ok;
}
