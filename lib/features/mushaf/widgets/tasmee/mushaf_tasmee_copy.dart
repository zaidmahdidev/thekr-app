import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tasmee_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_tasmee_models.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tasmee_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// The two lines of the tasmee bar for a given state.
class MushafTasmeeCopy {
  const MushafTasmeeCopy({
    required this.title,
    required this.detail,
    this.alert = false,
    this.showMode = true,
  });

  /// Main line: what is going on / what to do.
  final String title;

  /// Second line, beside the mode chip (counts, notes).
  final String detail;

  /// [title] is a problem to fix.
  final bool alert;

  /// The mode chip is shown beside [detail].
  final bool showMode;

  static String percent(double value) =>
      '${AppDigits.of((value * 100).round())}%';

  /// [result] is the finished test's summary (only read when finished).
  factory MushafTasmeeCopy.of(
    MushafTasmeeSessionState state,
    MushafTasmeeResult Function() result,
  ) {
    final s = state.status;
    final words =
        AppLanguage.l10n.tasmeeWords(AppDigits.of(s.completedWords), AppDigits.of(s.totalWords));

    if (s.needsModel) {
      return MushafTasmeeCopy(
        title: s.downloadingModel
            ? AppLanguage.l10n.tasmeeDownloadingModel(percent(s.downloadProgress))
            : s.error.isNotEmpty
            ? s.error
            : AppLanguage.l10n.qDownloadTheRecitationModelTo,
        detail:
            AppLanguage.l10n.tasmeeModelOnce(AppDigits.of(MushafTasmeeEngine.modelSizeMb)),
        alert: !s.downloadingModel && s.error.isNotEmpty,
        showMode: false,
      );
    }

    if (s.mode == MushafTasmeeMode.teacher) {
      final verse = AppDigits.of(state.teacherIndex + 1);
      final total = state.teacherTotal;
      final detail =
          total > 0 && state.teacherPhase != MushafTeacherPhase.pageDone
          ? AppLanguage.l10n.tasmeeVerseOf(verse, AppDigits.of(total))
          : words;
      switch (state.teacherPhase) {
        case MushafTeacherPhase.qariPlaying:
          return MushafTasmeeCopy(
            title: state.teacherRetrying
                ? AppLanguage.l10n.teacherListenAgain(verse)
                : AppLanguage.l10n.teacherReading(verse, AppDigits.of(total)),
            detail: detail,
          );
        case MushafTeacherPhase.userRecording:
          return MushafTasmeeCopy(
            title: s.session == MushafTasmeeSession.preparing
                ? AppLanguage.l10n.qPreparingTheMicrophone
                : s.engine == MushafTasmeeEngineKind.online
                ? AppLanguage.l10n.yourTurnStop(verse)
                : AppLanguage.l10n.yourTurn(verse),
            detail: detail,
          );
        case MushafTeacherPhase.evaluating:
          return MushafTasmeeCopy(title: AppLanguage.l10n.qChecking, detail: detail);
        case MushafTeacherPhase.pageDone:
          final accuracy = result().accuracy;
          return MushafTasmeeCopy(
            title: accuracy == null
                ? AppLanguage.l10n.qYouFinishedThePageMay
                : AppLanguage.l10n.pageDoneAccuracy(percent(accuracy)),
            detail: words,
          );
        case MushafTeacherPhase.idle:
          if (s.session == MushafTasmeeSession.error) {
            return MushafTasmeeCopy(
              title: s.error,
              detail: detail,
              alert: true,
            );
          }
          return MushafTasmeeCopy(
            title: state.teacherIndex > 0
                ? AppLanguage.l10n.continueFromVerse(verse)
                : AppLanguage.l10n.qTapSoTheReciterReads,
            detail: detail,
          );
      }
    }

    switch (s.session) {
      case MushafTasmeeSession.idle:
        return MushafTasmeeCopy(
          title: AppLanguage.l10n.qTapToStartThenRecite,
          detail: words,
        );
      case MushafTasmeeSession.preparing:
        return MushafTasmeeCopy(title: AppLanguage.l10n.qPreparingTheEngine, detail: words);
      case MushafTasmeeSession.recording:
        return MushafTasmeeCopy(
          title: s.engine == MushafTasmeeEngineKind.online
              ? AppLanguage.l10n.qRecordingTapToStopWhen
              : s.awaitingStart
              ? AppLanguage.l10n.qStartRecitingFromAnyVerse
              : AppLanguage.l10n.qListening,
          detail: words,
        );
      case MushafTasmeeSession.paused:
        return MushafTasmeeCopy(
          title: s.correction != null ? AppLanguage.l10n.qCorrectTheWordThenContinue : AppLanguage.l10n.qPaused,
          detail: words,
        );
      case MushafTasmeeSession.processing:
        return MushafTasmeeCopy(title: AppLanguage.l10n.qChecking, detail: words);
      case MushafTasmeeSession.finished:
        final r = result();
        final accuracy = r.accuracy;
        return MushafTasmeeCopy(
          title: !r.matched
              ? AppLanguage.l10n.qTheRecitationWasNotRecognised
              : accuracy == null
              ? AppLanguage.l10n.qRecitationComplete
              : AppLanguage.l10n.recitationDoneAccuracy(percent(accuracy)),
          detail: words,
          alert: !r.matched,
        );
      case MushafTasmeeSession.error:
        return MushafTasmeeCopy(
          title: s.error.isEmpty ? AppLanguage.l10n.tasmeeErrGeneric : s.error,
          detail: words,
          alert: true,
        );
    }
  }
}
