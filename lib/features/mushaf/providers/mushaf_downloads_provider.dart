import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_audio_downloads.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_reciter.dart';

/// A download in progress.
@immutable
class MushafDownloadJob {
  final MushafReciter reciter;
  final int fromSurah;
  final int toSurah;

  /// 0..1 over all the verses of the range.
  final double progress;

  /// Surah being saved now.
  final int surah;

  const MushafDownloadJob({
    required this.reciter,
    required this.fromSurah,
    required this.toSurah,
    required this.progress,
    required this.surah,
  });
}

@immutable
class MushafDownloadsState {
  final MushafDownloadJob? job;

  /// Changes whenever saved files change, so lists of saved surahs refresh.
  final int revision;

  /// Set when the last download stopped on an error.
  final bool failed;

  const MushafDownloadsState({
    this.job,
    this.revision = 0,
    this.failed = false,
  });
}

/// Saving recitations for offline listening. One download runs at a time;
/// it keeps going while the user reads (the provider lives app-wide).
class MushafDownloadsNotifier extends StateNotifier<MushafDownloadsState> {
  MushafDownloadsNotifier() : super(const MushafDownloadsState());

  bool _cancel = false;

  Future<void> start(MushafReciter reciter, int fromSurah, int toSurah) async {
    if (state.job != null) return;
    final from = fromSurah <= toSurah ? fromSurah : toSurah;
    final to = fromSurah <= toSurah ? toSurah : fromSurah;
    _cancel = false;
    state = MushafDownloadsState(
      job: MushafDownloadJob(
        reciter: reciter,
        fromSurah: from,
        toSurah: to,
        progress: 0,
        surah: from,
      ),
      revision: state.revision,
    );
    final ok = await MushafAudioDownloads.download(
      reciter,
      fromSurah: from,
      toSurah: to,
      isCancelled: () => _cancel,
      onProgress: (p, surah) {
        final job = state.job;
        if (job == null || !mounted) return;
        state = MushafDownloadsState(
          job: MushafDownloadJob(
            reciter: job.reciter,
            fromSurah: job.fromSurah,
            toSurah: job.toSurah,
            progress: p,
            surah: surah,
          ),
          revision: state.revision,
        );
      },
    );
    if (!mounted) return;
    state = MushafDownloadsState(revision: state.revision + 1, failed: !ok);
  }

  void cancel() => _cancel = true;

  void deleteSurah(MushafReciter reciter, int surah) {
    MushafAudioDownloads.deleteSurah(reciter, surah);
    state = MushafDownloadsState(job: state.job, revision: state.revision + 1);
  }

  void deleteAll([MushafReciter? reciter]) {
    MushafAudioDownloads.deleteAll(reciter);
    state = MushafDownloadsState(job: state.job, revision: state.revision + 1);
  }
}

final mushafDownloadsProvider =
    StateNotifierProvider<MushafDownloadsNotifier, MushafDownloadsState>(
      (ref) => MushafDownloadsNotifier(),
    );

/// Saved surahs per reciter (only reciters with at least one), refreshed
/// when downloads change.
final mushafSavedSurahsProvider = Provider<Map<MushafReciter, List<int>>>((
  ref,
) {
  ref.watch(mushafDownloadsProvider.select((s) => s.revision));
  return {
    for (final r in MushafReciter.all)
      if (MushafAudioDownloads.savedSurahs(r) case final saved
          when saved.isNotEmpty)
        r: saved.toList()..sort(),
  };
});
