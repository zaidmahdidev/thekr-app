import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_tasmee_models.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tasmee_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_copy.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_correction_card.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_icon_button.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_mode_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_progress_line.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_record_button.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_result_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_settings_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_status_text.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Floating bar at the foot of the reader while testing, shaped like the
/// recitation player: the big record / stop button, what is going on with
/// the mode and the progress, show-words, start over and settings, and a
/// thin progress line. In corrector mode the word to correct rises above
/// it. The result opens by itself when a test finishes (once per test).
class MushafTasmeeBar extends ConsumerStatefulWidget {
  const MushafTasmeeBar({super.key});

  @override
  ConsumerState<MushafTasmeeBar> createState() => _MushafTasmeeBarState();
}

class _MushafTasmeeBarState extends ConsumerState<MushafTasmeeBar> {
  bool _resultOpen = false;

  Future<void> _openResult() async {
    // Leaving tasmee also ends the test: that is not a result to show.
    // Wait a frame, so a test being left is seen as left.
    await Future<void>.delayed(Duration.zero);
    if (_resultOpen || !mounted) return;
    if (!ref.read(mushafTasmeeProvider).active) return;
    _resultOpen = true;
    final result = ref.read(mushafTasmeeSessionProvider.notifier).result();
    await showMushafTasmeeResult(context, result);
    _resultOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(
      mushafTasmeeSessionProvider.select((s) => s.resultRequest),
      (previous, next) {
        if (previous != null && next != previous) _openResult();
      },
    );
    final palette = ref.watch(mushafPaletteProvider);
    final session = ref.watch(mushafTasmeeSessionProvider);
    final notifier = ref.read(mushafTasmeeSessionProvider.notifier);
    final status = session.status;
    final teacher = status.mode == MushafTasmeeMode.teacher;
    final copy = MushafTasmeeCopy.of(session, notifier.result);

    final hasResult =
        (!teacher && status.session == MushafTasmeeSession.finished) ||
        (teacher && session.teacherPhase == MushafTeacherPhase.pageDone);
    final working =
        status.session == MushafTasmeeSession.preparing ||
        status.session == MushafTasmeeSession.processing ||
        session.teacherPhase == MushafTeacherPhase.evaluating;
    final running = status.busy || session.teaching;

    final MushafRecordButtonKind kind;
    if (status.needsModel) {
      kind = status.downloadingModel
          ? MushafRecordButtonKind.downloading
          : MushafRecordButtonKind.download;
    } else if (teacher) {
      kind = session.teaching
          ? (working
                ? MushafRecordButtonKind.busy
                : MushafRecordButtonKind.stop)
          : MushafRecordButtonKind.record;
    } else if (working) {
      kind = MushafRecordButtonKind.busy;
    } else if (status.session == MushafTasmeeSession.recording ||
        status.session == MushafTasmeeSession.paused) {
      kind = MushafRecordButtonKind.stop;
    } else {
      kind = MushafRecordButtonKind.record;
    }
    final listening =
        status.session == MushafTasmeeSession.recording &&
        status.correction == null;

    final progress = status.needsModel
        ? status.downloadProgress
        : teacher && session.teacherTotal > 0
        ? session.teacherIndex / session.teacherTotal
        : status.progress;

    final correction = status.correction;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.insets.md,
        0,
        context.insets.md,
        context.insets.sm + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: Alignment.bottomCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: correction == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      key: ValueKey(correction.key),
                      padding: EdgeInsets.only(bottom: context.insets.sm),
                      child: MushafTasmeeCorrectionCard(correction: correction),
                    ),
            ),
          ),
          Material(
            color: palette.brand,
            elevation: 6,
            shadowColor: palette.ink.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(context.corners.xl),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(8.w, 8.h, 2.w, 7.h),
                  child: Row(
                    children: [
                      MushafTasmeeRecordButton(
                        palette: palette,
                        kind: kind,
                        listening: listening,
                        progress: status.downloadProgress,
                        onTap: notifier.toggle,
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: MushafTasmeeStatusText(
                          palette: palette,
                          copy: copy,
                          mode: status.mode,
                          onMode: working || running
                              ? null
                              : () => showMushafTasmeeModes(context),
                          onTap: hasResult ? _openResult : null,
                        ),
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        child: status.mode == MushafTasmeeMode.tasmee
                            ? MushafTasmeeIconButton(
                                icon: status.showAllWords
                                    ? HugeIcons.strokeRoundedViewOff
                                    : HugeIcons.strokeRoundedView,
                                tooltip: status.showAllWords
                                    ? context.l10n.qHideWords
                                    : context.l10n.qShowWords,
                                color: palette.onBrand,
                                active: status.showAllWords,
                                onTap:
                                    status.session ==
                                        MushafTasmeeSession.recording
                                    ? null
                                    : notifier.toggleWords,
                              )
                            : const SizedBox.shrink(),
                      ),
                      MushafTasmeeIconButton(
                        icon: HugeIcons.strokeRoundedRepeat,
                        tooltip: context.l10n.qStartOver,
                        color: palette.onBrand,
                        onTap: working || (status.busy && !teacher)
                            ? null
                            : notifier.retry,
                      ),
                      MushafTasmeeIconButton(
                        icon: HugeIcons.strokeRoundedSettings02,
                        tooltip: context.l10n.qRecitationSettings,
                        color: palette.onBrand,
                        onTap: working || running
                            ? null
                            : () => showMushafTasmeeSettings(context),
                      ),
                    ],
                  ),
                ),
                MushafTasmeeProgressLine(
                  value: progress,
                  color: palette.onBrand,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
