import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:quran_library/quran_library.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_tasmee_models.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_bar.dart';

/// How a word looks while the user recites from memory.
enum MushafTasmeeWord {
  /// Not reached yet: hidden (unless "show all words" is on).
  hidden,

  /// Being recited now.
  current,

  /// Recited correctly.
  correct,

  /// Recited with a mistake.
  incorrect,
}

/// The word marks of the tested page, kept aside while teacher mode tests
/// one verse (the engine forgets the other verses' marks when it judges a
/// single verse, so they are put back afterwards).
class MushafTasmeeMarks {
  MushafTasmeeMarks._(this._statuses, this._kinds);

  final Map<String, TasmeeWordStatus> _statuses;
  final Map<String, TasmeeErrorKind> _kinds;
}

/// Bridge to the recitation-testing (tasmee) engine of `quran_library`.
///
/// The engine listens to the microphone and marks each word of the page as
/// the user recites. It works on "the current page" of the library, so the
/// reader tells it which page is on screen, and reads back the status of
/// every word to draw it.
///
/// This is the only place that talks to the library's tasmee code: the
/// reader's widgets and providers see app types only
/// (see `models/mushaf_tasmee_models.dart`).
class MushafTasmeeEngine {
  MushafTasmeeEngine._();

  static TasmeeCtrl get _ctrl => TasmeeCtrl.instance;

  /// Approximate size of the offline model, for the download prompt.
  static const int modelSizeMb = 73;

  static bool get isActive {
    try {
      return _ctrl.state.isTasmeeMode.value;
    } catch (_) {
      return false;
    }
  }

  /// Page the engine is testing (-1 when off).
  static int get page {
    try {
      return _ctrl.state.currentRangePage;
    } catch (_) {
      return -1;
    }
  }

  static bool get showAllWords {
    try {
      return _ctrl.state.showAllWords.value;
    } catch (_) {
      return false;
    }
  }

  /// The words of the tested page are drawn with this font when hidden: it
  /// keeps their shapes and spacing but paints nothing (a colour font
  /// ignores a transparent text colour).
  static String hiddenFontFamily(int page) =>
      QuranFontsService.getTransparentFontFamily(page - 1);

  /// The hidden font of [page] is registered. Each page has its own: one
  /// not loaded yet would draw the hidden words in a fallback font (wrong
  /// letters, taller lines).
  static bool hiddenFontReadyFor(int page) {
    try {
      return QuranFontsService.isTransparentPageReady(page);
    } catch (_) {
      return false;
    }
  }

  /// Loads the hidden font of [page] (true once it is registered).
  static Future<bool> loadHiddenFont(int page) async {
    if (page < 1 || page > 604) return false;
    try {
      return await QuranFontsService.ensureTransparentFont(page);
    } catch (_) {
      return false;
    }
  }

  static bool get hiddenFontReady {
    try {
      return _ctrl.state.transparentFontsReady.value;
    } catch (_) {
      return false;
    }
  }

  /// Tells the engine which page is on screen (it tests that page).
  static void setPage(int page) {
    try {
      final current = QuranCtrl.instance.state.currentPageNumber;
      if (current.value != page) current.value = page;
    } catch (_) {}
  }

  static Future<void> enter(int page) async {
    try {
      setPage(page);
      await _ctrl.enterTasmeeMode();
    } catch (e) {
      debugPrint('MushafTasmeeEngine.enter failed: $e');
    }
  }

  static void exit() {
    try {
      _ctrl.exitTasmeeMode();
    } catch (_) {}
  }

  static MushafTasmeeWord? statusOf(int ayahUq, int wordNumber) {
    if (!isActive) return null;
    try {
      return switch (_ctrl.wordStatusOf('$ayahUq:$wordNumber')) {
        TasmeeWordStatus.hidden => MushafTasmeeWord.hidden,
        TasmeeWordStatus.current => MushafTasmeeWord.current,
        TasmeeWordStatus.correct => MushafTasmeeWord.correct,
        TasmeeWordStatus.incorrect => MushafTasmeeWord.incorrect,
      };
    } catch (_) {
      return null;
    }
  }

  /// Calls [onChange] whenever anything the page draws changes. Returns a
  /// function that stops listening.
  static VoidCallback listen(VoidCallback onChange) {
    try {
      final s = _ctrl.state;
      void emit(Object? _) => onChange();
      final subs = <StreamSubscription<Object?>>[
        s.isTasmeeMode.stream.listen(emit),
        s.wordStatuses.stream.listen(emit),
        s.currentWordKey.stream.listen(emit),
        s.showAllWords.stream.listen(emit),
        s.transparentFontsReady.stream.listen(emit),
      ];
      return () {
        for (final sub in subs) {
          sub.cancel();
        }
      };
    } catch (_) {
      return () {};
    }
  }

  // ------------------------------------------------------------ controls

  /// Calls [onChange] whenever anything the tasmee bar shows changes.
  /// Returns a function that stops listening.
  static VoidCallback listenControls(VoidCallback onChange) {
    try {
      final s = _ctrl.state;
      void emit(Object? _) => onChange();
      final subs = <StreamSubscription<Object?>>[
        s.isTasmeeMode.stream.listen(emit),
        s.mode.stream.listen(emit),
        s.showAllWords.stream.listen(emit),
        s.sessionState.stream.listen(emit),
        s.wordStatuses.stream.listen(emit),
        s.activeWordCorrection.stream.listen(emit),
        s.wordRetryOutcome.stream.listen(emit),
        s.wordRetryFeedback.stream.listen(emit),
        s.isWordRetryListening.stream.listen(emit),
        s.isAwaitingStart.stream.listen(emit),
        s.lastResult.stream.listen(emit),
        s.lastError.stream.listen(emit),
        s.engineMode.stream.listen(emit),
        s.serverUrl.stream.listen(emit),
        s.isModelReady.stream.listen(emit),
        s.isDownloadingModel.stream.listen(emit),
        s.modelDownloadProgress.stream.listen(emit),
        s.isPreparingEngine.stream.listen(emit),
        s.completedWords.stream.listen(emit),
        s.totalWords.stream.listen(emit),
      ];
      return () {
        for (final sub in subs) {
          sub.cancel();
        }
      };
    } catch (_) {
      return () {};
    }
  }

  /// Everything the bar shows, read at once.
  static MushafTasmeeStatus status() {
    try {
      final s = _ctrl.state;
      final result = s.lastResult.value;
      final raw = s.sessionState.value;
      final error = friendlyError(s.lastError.value);
      final correction = s.activeWordCorrection.value;
      final feedback = s.wordRetryFeedback.value;

      MushafTasmeeSession session;
      if (s.isPreparingEngine.value) {
        session = MushafTasmeeSession.preparing;
      } else {
        session = switch (raw) {
          RecitationState.idle => MushafTasmeeSession.idle,
          RecitationState.connecting => MushafTasmeeSession.preparing,
          RecitationState.recording => MushafTasmeeSession.recording,
          RecitationState.paused => MushafTasmeeSession.paused,
          RecitationState.processing => MushafTasmeeSession.processing,
          RecitationState.error => MushafTasmeeSession.error,
          RecitationState.finished =>
            result != null
                ? MushafTasmeeSession.finished
                : MushafTasmeeSession.idle,
        };
      }
      // A failure outside a session (model download, page data, server).
      if (session == MushafTasmeeSession.idle &&
          error.isNotEmpty &&
          result == null) {
        session = MushafTasmeeSession.error;
      }

      return MushafTasmeeStatus(
        mode: _modeOf(s.mode.value),
        session: session,
        engine: s.engineMode.value == TasmeeEngineMode.online
            ? MushafTasmeeEngineKind.online
            : MushafTasmeeEngineKind.offline,
        serverUrl: s.serverUrl.value,
        showAllWords: s.showAllWords.value,
        modelReady: s.isModelReady.value,
        downloadingModel: s.isDownloadingModel.value,
        downloadProgress: s.modelDownloadProgress.value.clamp(0.0, 1.0),
        completedWords: s.completedWords.value,
        totalWords: s.totalWords.value,
        error: error,
        hasResult: result != null,
        awaitingStart: s.isAwaitingStart.value,
        correction: correction == null
            ? null
            : MushafWordCorrection(
                key: correction.key,
                word: correction.wordText,
                kind: _kindOf(correction.errorKind),
                errorType: correction.errorType,
                expected: correction.expectedSymbol,
                spoken: correction.predictedSymbol,
                surah: correction.suraIdx,
                ayah: correction.ayaIdx,
              ),
        wordRetry: s.isWordRetryListening.value
            ? MushafWordRetry.listening
            : switch (s.wordRetryOutcome.value) {
                TasmeeWordRetryOutcome.correct => MushafWordRetry.correct,
                TasmeeWordRetryOutcome.incorrect => MushafWordRetry.incorrect,
                null => MushafWordRetry.none,
              },
        retryFeedback: feedback == null
            ? null
            : MushafRetryFeedback(
                kind: _kindOf(feedback.kind),
                rule: feedback.ruleName,
              ),
      );
    } catch (_) {
      return const MushafTasmeeStatus();
    }
  }

  /// The library's messages carry raw exceptions; the reader shows plain
  /// Arabic instead.
  static String friendlyError(String raw) {
    final e = raw.trim();
    if (e.isEmpty) return '';
    if (e.contains('permission') || e.contains('إذن')) {
      return 'اسمح للتطبيق باستخدام الميكروفون من إعدادات الجهاز ثم أعد المحاولة';
    }
    if (e.contains('لم يصل أي صوت')) {
      return 'لم يصل صوت من الميكروفون، تأكّد من السماح للتطبيق باستخدامه';
    }
    if (e.contains('لم يتمكّن النموذج') || e.contains('التعرّف')) {
      return 'لم نتمكّن من تمييز التلاوة، اقرأ بصوت أوضح وقرّب الهاتف منك';
    }
    if (e.startsWith('فشل تنزيل')) {
      return 'تعذّر تنزيل نموذج التسميع، تحقّق من الاتصال وحاول مجددًا';
    }
    if (e.startsWith('خطأ في تهيئة')) {
      return 'تعذّر تجهيز محرّك التسميع، حاول مجددًا';
    }
    if (e.startsWith('خطأ في التقييم')) {
      return 'تعذّر تقييم التلاوة، أعد المحاولة';
    }
    if (e.startsWith('تعذّر بدء التسجيل')) {
      return 'تعذّر بدء التسجيل، تأكّد من إذن الميكروفون وحاول مجددًا';
    }
    if (e.contains('مرجع') || e.startsWith('خطأ في تجهيز')) {
      return 'تعذّر تجهيز هذه الصفحة للتسميع، حاول بعد لحظات';
    }
    if (e.contains('عنوان خادم')) {
      return 'أدخل عنوان خادم التسميع من الإعدادات قبل البدء';
    }
    if (e.contains('خادم')) {
      return 'تعذّر الوصول إلى خادم التسميع، تحقّق من العنوان والاتصال';
    }
    // Messages written in Arabic by the library are kept; anything else
    // (an exception in English) gets a generic sentence.
    final arabic = RegExp(r'[؀-ۿ]').hasMatch(e);
    return arabic && e.length < 120 ? e : 'تعذّر إكمال التسميع، حاول مجددًا';
  }

  static MushafTasmeeMode _modeOf(TasmeeMode mode) => switch (mode) {
    TasmeeMode.tasmee => MushafTasmeeMode.tasmee,
    TasmeeMode.corrector => MushafTasmeeMode.corrector,
    TasmeeMode.teacher => MushafTasmeeMode.teacher,
  };

  static MushafTasmeeMistakeKind _kindOf(TasmeeErrorKind kind) =>
      switch (kind) {
        TasmeeErrorKind.tajweed => MushafTasmeeMistakeKind.tajweed,
        TasmeeErrorKind.tashkeel => MushafTasmeeMistakeKind.tashkeel,
        _ => MushafTasmeeMistakeKind.pronunciation,
      };

  static MushafTasmeeMistakeKind _kindOfType(String type) => switch (type) {
    'tajweed' => MushafTasmeeMistakeKind.tajweed,
    'tashkeel' => MushafTasmeeMistakeKind.tashkeel,
    _ => MushafTasmeeMistakeKind.pronunciation,
  };

  // ------------------------------------------------------------- session

  static Future<void> startRecording() async {
    try {
      await _ctrl.startRecording();
    } catch (e) {
      debugPrint('MushafTasmeeEngine.startRecording failed: $e');
    }
  }

  static Future<void> stopRecording() async {
    try {
      await _ctrl.stopRecording();
    } catch (e) {
      debugPrint('MushafTasmeeEngine.stopRecording failed: $e');
    }
  }

  /// Starts the test again on the same page (words hidden again) and
  /// clears the last result, so the bar is back to "press to start".
  static Future<void> retry() async {
    try {
      await _ctrl.retryTasmee();
      _settleIdle();
    } catch (e) {
      debugPrint('MushafTasmeeEngine.retry failed: $e');
    }
  }

  /// Forgets the last result and error (the page changed under it).
  static void clearResult() {
    try {
      final s = _ctrl.state;
      if (_ctrl.isRecording || _ctrl.isProcessing) return;
      s.lastResult.value = null;
      s.lastError.value = '';
      _settleIdle();
    } catch (_) {}
  }

  /// A finished / failed session that was cleared is idle again (the
  /// library leaves the last state until the next recording).
  static void _settleIdle() {
    final s = _ctrl.state;
    final raw = s.sessionState.value;
    if (raw == RecitationState.finished || raw == RecitationState.error) {
      s.sessionState.value = RecitationState.idle;
    }
  }

  static Future<void> setMode(MushafTasmeeMode mode) async {
    try {
      await _ctrl.setMode(switch (mode) {
        MushafTasmeeMode.tasmee => TasmeeMode.tasmee,
        MushafTasmeeMode.corrector => TasmeeMode.corrector,
        MushafTasmeeMode.teacher => TasmeeMode.teacher,
      });
      _settleIdle();
    } catch (e) {
      debugPrint('MushafTasmeeEngine.setMode failed: $e');
    }
  }

  /// Shows / hides every word of the page (tasmee mode only; the other
  /// modes always show them).
  static void toggleShowAllWords() {
    try {
      _ctrl.toggleShowAllWords();
    } catch (_) {}
  }

  // -------------------------------------------------------------- engine

  static void setEngine(MushafTasmeeEngineKind kind) {
    try {
      _ctrl.setEngineMode(
        kind == MushafTasmeeEngineKind.online
            ? TasmeeEngineMode.online
            : TasmeeEngineMode.offline,
      );
      // An error about the other engine no longer applies.
      _ctrl.state.lastError.value = '';
    } catch (_) {}
  }

  static void setServerUrl(String url) {
    try {
      _ctrl.setServerUrl(url);
    } catch (_) {}
  }

  static Future<bool> testServer() async {
    try {
      return await _ctrl.testServerConnection();
    } catch (_) {
      return false;
    }
  }

  static Future<bool> downloadModel() async {
    try {
      _ctrl.state.lastError.value = '';
      return await _ctrl.downloadModelIfNeeded();
    } catch (_) {
      return false;
    }
  }

  /// Removes the offline model from the device (frees its space).
  static Future<void> deleteModel() async {
    try {
      if (_ctrl.isRecording || _ctrl.isProcessing) return;
      await TasmeeModelService().deleteModel();
      _ctrl.state.isModelReady.value = false;
      _ctrl.state.modelDownloadProgress.value = 0;
    } catch (e) {
      debugPrint('MushafTasmeeEngine.deleteModel failed: $e');
    }
  }

  // ---------------------------------------------------- word correction

  static Future<void> retryWord() async {
    try {
      await _ctrl.startWordRetry();
    } catch (e) {
      debugPrint('MushafTasmeeEngine.retryWord failed: $e');
    }
  }

  /// Accepts the corrected word (marked right) or skips it (stays wrong),
  /// then the paused test goes on.
  static Future<void> resolveWord({required bool accepted}) async {
    try {
      await _ctrl.resolveWordCorrection(accepted: accepted);
    } catch (e) {
      debugPrint('MushafTasmeeEngine.resolveWord failed: $e');
    }
  }

  // ------------------------------------------------------------- teacher

  /// Verses of the tested page, in order.
  static int get verseCount {
    try {
      return _ctrl.rangeAyahCount;
    } catch (_) {
      return 0;
    }
  }

  /// Unique number of the verse at [index] of the tested page (-1 if none).
  static int verseUq(int index) {
    try {
      return _ctrl.rangeAyahUQ(index);
    } catch (_) {
      return -1;
    }
  }

  /// Records the reader reciting only the verse at [index].
  static Future<void> startVerseRecording(int index) async {
    try {
      await _ctrl.startAyahRecording(index);
    } catch (e) {
      debugPrint('MushafTasmeeEngine.startVerseRecording failed: $e');
    }
  }

  /// The microphone is open or the attempt is being judged.
  static bool get sessionRunning {
    try {
      final s = _ctrl.state;
      return s.isPreparingEngine.value ||
          switch (s.sessionState.value) {
            RecitationState.connecting ||
            RecitationState.recording ||
            RecitationState.paused ||
            RecitationState.processing => true,
            _ => false,
          };
    } catch (_) {
      return false;
    }
  }

  /// After an attempt ends: lets the engine finish judging it and releases
  /// its session, so the next one starts clean.
  static Future<void> settleAttempt() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    // No-op when the engine already released the session itself.
    await stopRecording();
  }

  /// The last attempt is good enough to move on (no mistake in the letters;
  /// tashkeel and madd-length notes do not hold the reader back).
  static bool get lastAttemptPassed {
    try {
      final result = _ctrl.state.lastResult.value;
      return result != null && isRecitationAcceptable(result);
    } catch (_) {
      return false;
    }
  }

  static MushafTasmeeMarks marks() {
    final s = _ctrl.state;
    return MushafTasmeeMarks._(
      Map.of(s.wordStatuses),
      Map.of(s.wordErrorKinds),
    );
  }

  /// Puts back the marks of every verse but [exceptUq].
  static void restoreMarks(MushafTasmeeMarks marks, {required int exceptUq}) {
    try {
      final s = _ctrl.state;
      bool other(String key) => !key.startsWith('$exceptUq:');
      s.wordStatuses.addAll({
        for (final e in marks._statuses.entries)
          if (other(e.key)) e.key: e.value,
      });
      s.wordErrorKinds.addAll({
        for (final e in marks._kinds.entries)
          if (other(e.key)) e.key: e.value,
      });
      s.completedWords.value = s.wordStatuses.values
          .where((v) => v != TasmeeWordStatus.hidden)
          .length;
    } catch (_) {}
  }

  // -------------------------------------------------------------- result

  /// Mistakes of the last session.
  static List<MushafTasmeeMistake> lastMistakes() {
    try {
      final result = _ctrl.state.lastResult.value;
      if (result == null || !result.hasMatch) return const [];
      return [
        for (final e in result.errors)
          MushafTasmeeMistake(
            word: (e.wordText ?? '').trim(),
            description: e.description,
            kind: _kindOfType(e.errorType),
            surah: e.suraIdx,
            ayah: e.ayaIdx,
          ),
      ];
    } catch (_) {
      return const [];
    }
  }

  /// Summary of the test on the page: words said right / wrong as the
  /// engine finally judged them, and the mistakes of the last session
  /// ([mistakes] replaces them, for teacher mode's verse-by-verse runs).
  static MushafTasmeeResult result({List<MushafTasmeeMistake>? mistakes}) {
    try {
      final s = _ctrl.state;
      final last = s.lastResult.value;
      var correct = 0;
      var wrong = 0;
      for (final v in s.wordStatuses.values) {
        if (v == TasmeeWordStatus.correct) correct++;
        if (v == TasmeeWordStatus.incorrect) wrong++;
      }
      final matched = mistakes != null || (last != null && last.hasMatch);
      if (!matched) {
        final message = friendlyError(
          last?.noMatchMessage ?? s.lastError.value,
        );
        return MushafTasmeeResult(
          matched: false,
          message: message.isEmpty
              ? 'لم نتمكّن من تمييز التلاوة، اقرأ بصوت أوضح وقرّب الهاتف منك'
              : message,
        );
      }
      final kinds = <MushafTasmeeMistakeKind, int>{};
      for (final k in s.wordErrorKinds.values) {
        final kind = _kindOf(k);
        kinds[kind] = (kinds[kind] ?? 0) + 1;
      }
      return MushafTasmeeResult(
        matched: true,
        correctWords: correct,
        wrongWords: wrong,
        kinds: kinds,
        mistakes: mistakes ?? lastMistakes(),
      );
    } catch (_) {
      return const MushafTasmeeResult(matched: false);
    }
  }
}

/// The recording bar at the foot of the reader while testing (record /
/// stop, mode, settings, model download, results). Kept under this name so
/// the reader screen needs no change.
class MushafTasmeeControls extends StatelessWidget {
  const MushafTasmeeControls({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) => const MushafTasmeeBar();
}
