import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';

/// First verse of each of the 240 hizb quarters, computed once.
final mushafQuarterStartsProvider = Provider<List<MushafAyah>>(
  (ref) => MushafEngine.quarterStarts(),
);

/// The quarters of each juz, index = juz - 1.
final mushafJuzQuartersProvider = Provider<List<List<MushafAyah>>>((ref) {
  final groups = List.generate(MushafEngine.juzCount, (_) => <MushafAyah>[]);
  for (final q in ref.watch(mushafQuarterStartsProvider)) {
    final juz = ((q.quarter - 1) ~/ 8).clamp(0, MushafEngine.juzCount - 1);
    groups[juz].add(q);
  }
  return groups;
});

/// Where the reader stands, for highlighting the index rows.
class MushafIndexPosition {
  final int surah;
  final int juz;
  final int quarter;

  const MushafIndexPosition({
    required this.surah,
    required this.juz,
    required this.quarter,
  });
}

final mushafIndexPositionProvider = Provider<MushafIndexPosition>((ref) {
  final page = ref.watch(mushafReaderProvider.select((s) => s.page));
  return MushafIndexPosition(
    surah: MushafEngine.surahOfPage(page),
    juz: MushafEngine.juzOfPage(page),
    quarter: MushafEngine.quarterOfPage(page),
  );
});
