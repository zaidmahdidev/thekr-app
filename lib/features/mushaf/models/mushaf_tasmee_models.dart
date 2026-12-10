import 'package:flutter/foundation.dart';

/// How a recitation test runs.
enum MushafTasmeeMode {
  /// Words hidden; each appears as the reader recites it.
  tasmee('تسميع', 'الكلمات مخفية وتظهر مع التلاوة'),

  /// Words shown; the first mistake pauses the test until it is corrected.
  corrector('مصحّح', 'الكلمات ظاهرة ويُنبَّه على الخطأ'),

  /// A reciter reads each verse, then the reader repeats it.
  teacher('معلّم', 'يتلو القارئ الآية ثم تعيدها بعده');

  final String title;
  final String description;
  const MushafTasmeeMode(this.title, this.description);
}

/// Where the recitation is analysed.
enum MushafTasmeeEngineKind {
  /// On the device (model downloaded once), live word by word.
  offline,

  /// On a server, after the reader stops (no live marking).
  online,
}

/// Where the current test session is.
enum MushafTasmeeSession {
  idle,

  /// Loading the model / connecting before the microphone opens.
  preparing,
  recording,

  /// Recording held (corrector mode, waiting for a word correction).
  paused,
  processing,
  finished,
  error,
}

/// Kind of a recitation mistake.
enum MushafTasmeeMistakeKind {
  pronunciation('نطق'),
  tashkeel('تشكيل'),
  tajweed('تجويد');

  final String title;
  const MushafTasmeeMistakeKind(this.title);
}

/// Steps of teacher mode, verse by verse.
enum MushafTeacherPhase {
  idle,
  qariPlaying,
  userRecording,
  evaluating,
  pageDone,
}

/// Verdict of one attempt at re-saying a word (corrector mode).
enum MushafWordRetry { none, listening, correct, incorrect }

/// A word waiting to be corrected (corrector mode).
@immutable
class MushafWordCorrection {
  /// `ayahUq:wordNumber`, unique per word.
  final String key;
  final String word;
  final MushafTasmeeMistakeKind kind;

  /// 'insert' (extra), 'delete' (missing) or 'replace'.
  final String errorType;

  /// Reference / spoken sound symbols, when known.
  final String? expected;
  final String? spoken;
  final int surah;
  final int ayah;

  const MushafWordCorrection({
    required this.key,
    required this.word,
    required this.kind,
    required this.errorType,
    required this.surah,
    required this.ayah,
    this.expected,
    this.spoken,
  });
}

/// What was still wrong in the last attempt at a word.
@immutable
class MushafRetryFeedback {
  final MushafTasmeeMistakeKind kind;

  /// Name of the tajweed rule (المدّ، الغنّة…), when known.
  final String? rule;

  const MushafRetryFeedback({required this.kind, this.rule});
}

/// One mistake of a finished test.
@immutable
class MushafTasmeeMistake {
  final String word;
  final String description;
  final MushafTasmeeMistakeKind kind;
  final int? surah;
  final int? ayah;

  const MushafTasmeeMistake({
    required this.word,
    required this.description,
    required this.kind,
    this.surah,
    this.ayah,
  });
}

/// Summary of a finished test.
@immutable
class MushafTasmeeResult {
  /// False when the recitation could not be recognised at all.
  final bool matched;

  /// Why nothing matched (friendly Arabic), when [matched] is false.
  final String? message;
  final int correctWords;
  final int wrongWords;
  final Map<MushafTasmeeMistakeKind, int> kinds;
  final List<MushafTasmeeMistake> mistakes;

  const MushafTasmeeResult({
    required this.matched,
    this.message,
    this.correctWords = 0,
    this.wrongWords = 0,
    this.kinds = const {},
    this.mistakes = const [],
  });

  int get judgedWords => correctWords + wrongWords;

  /// 0..1, or null when no word was judged.
  double? get accuracy => judgedWords == 0 ? null : correctWords / judgedWords;
}

/// Everything the tasmee bar and sheets show, read from the engine at once.
@immutable
class MushafTasmeeStatus {
  final MushafTasmeeMode mode;
  final MushafTasmeeSession session;
  final MushafTasmeeEngineKind engine;
  final String serverUrl;
  final bool showAllWords;
  final bool modelReady;
  final bool downloadingModel;

  /// 0..1.
  final double downloadProgress;
  final int completedWords;
  final int totalWords;

  /// Friendly Arabic message of the last failure ('' when none).
  final String error;
  final bool hasResult;

  /// Listening for where the reader starts (before the first word).
  final bool awaitingStart;
  final MushafWordCorrection? correction;
  final MushafWordRetry wordRetry;
  final MushafRetryFeedback? retryFeedback;

  const MushafTasmeeStatus({
    this.mode = MushafTasmeeMode.tasmee,
    this.session = MushafTasmeeSession.idle,
    this.engine = MushafTasmeeEngineKind.offline,
    this.serverUrl = '',
    this.showAllWords = false,
    this.modelReady = false,
    this.downloadingModel = false,
    this.downloadProgress = 0,
    this.completedWords = 0,
    this.totalWords = 0,
    this.error = '',
    this.hasResult = false,
    this.awaitingStart = false,
    this.correction,
    this.wordRetry = MushafWordRetry.none,
    this.retryFeedback,
  });

  /// The offline model must be downloaded before the first test.
  bool get needsModel =>
      engine == MushafTasmeeEngineKind.offline && !modelReady;

  /// A session holds the microphone (or is about to).
  bool get busy =>
      session == MushafTasmeeSession.preparing ||
      session == MushafTasmeeSession.recording ||
      session == MushafTasmeeSession.paused ||
      session == MushafTasmeeSession.processing;

  double get progress =>
      totalWords == 0 ? 0 : (completedWords / totalWords).clamp(0, 1);
}
