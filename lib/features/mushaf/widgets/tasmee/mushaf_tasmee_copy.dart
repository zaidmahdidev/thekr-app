import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tasmee_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_tasmee_models.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tasmee_provider.dart';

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
        'الكلمات ${AppDigits.of(s.completedWords)} / ${AppDigits.of(s.totalWords)}';

    if (s.needsModel) {
      return MushafTasmeeCopy(
        title: s.downloadingModel
            ? 'جارٍ تنزيل النموذج ${percent(s.downloadProgress)}'
            : s.error.isNotEmpty
            ? s.error
            : 'نزّل نموذج التسميع للبدء',
        detail:
            'مرة واحدة · نحو ${AppDigits.of(MushafTasmeeEngine.modelSizeMb)} ميغابايت · يعمل دون إنترنت',
        alert: !s.downloadingModel && s.error.isNotEmpty,
        showMode: false,
      );
    }

    if (s.mode == MushafTasmeeMode.teacher) {
      final verse = AppDigits.of(state.teacherIndex + 1);
      final total = state.teacherTotal;
      final detail =
          total > 0 && state.teacherPhase != MushafTeacherPhase.pageDone
          ? 'الآية $verse / ${AppDigits.of(total)}'
          : words;
      switch (state.teacherPhase) {
        case MushafTeacherPhase.qariPlaying:
          return MushafTasmeeCopy(
            title: state.teacherRetrying
                ? 'استمع مجددًا، يتلو القارئ الآية $verse'
                : 'يتلو القارئ الآية $verse من ${AppDigits.of(total)}',
            detail: detail,
          );
        case MushafTeacherPhase.userRecording:
          return MushafTasmeeCopy(
            title: s.session == MushafTasmeeSession.preparing
                ? 'جارٍ تجهيز الميكروفون…'
                : s.engine == MushafTasmeeEngineKind.online
                ? 'دورك الآن، اتلُ الآية $verse ثم اضغط للإيقاف'
                : 'دورك الآن، اتلُ الآية $verse',
            detail: detail,
          );
        case MushafTeacherPhase.evaluating:
          return MushafTasmeeCopy(title: 'جارٍ التقييم…', detail: detail);
        case MushafTeacherPhase.pageDone:
          final accuracy = result().accuracy;
          return MushafTasmeeCopy(
            title: accuracy == null
                ? 'أتممت الصفحة، بارك الله فيك'
                : 'أتممت الصفحة · الدقة ${percent(accuracy)}',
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
                ? 'اضغط للمتابعة من الآية $verse'
                : 'اضغط ليتلو القارئ ثم أعد بعده',
            detail: detail,
          );
      }
    }

    switch (s.session) {
      case MushafTasmeeSession.idle:
        return MushafTasmeeCopy(
          title: 'اضغط للبدء ثم اقرأ من حفظك',
          detail: words,
        );
      case MushafTasmeeSession.preparing:
        return MushafTasmeeCopy(title: 'جارٍ تجهيز المحرّك…', detail: words);
      case MushafTasmeeSession.recording:
        return MushafTasmeeCopy(
          title: s.engine == MushafTasmeeEngineKind.online
              ? 'جارٍ التسجيل، اضغط للإيقاف عند الانتهاء'
              : s.awaitingStart
              ? 'ابدأ التلاوة من أي آية في الصفحة'
              : 'جارٍ الاستماع…',
          detail: words,
        );
      case MushafTasmeeSession.paused:
        return MushafTasmeeCopy(
          title: s.correction != null ? 'صحّح الكلمة ثم تابع' : 'متوقف مؤقتًا',
          detail: words,
        );
      case MushafTasmeeSession.processing:
        return MushafTasmeeCopy(title: 'جارٍ التقييم…', detail: words);
      case MushafTasmeeSession.finished:
        final r = result();
        final accuracy = r.accuracy;
        return MushafTasmeeCopy(
          title: !r.matched
              ? 'لم تُميَّز التلاوة · اضغط للتفاصيل'
              : accuracy == null
              ? 'اكتمل التسميع'
              : 'اكتمل التسميع · الدقة ${percent(accuracy)}',
          detail: words,
          alert: !r.matched,
        );
      case MushafTasmeeSession.error:
        return MushafTasmeeCopy(
          title: s.error.isEmpty ? 'تعذّر إكمال التسميع، حاول مجددًا' : s.error,
          detail: words,
          alert: true,
        );
    }
  }
}
