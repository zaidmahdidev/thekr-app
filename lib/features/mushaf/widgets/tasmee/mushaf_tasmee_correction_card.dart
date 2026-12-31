import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_tasmee_models.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tasmee_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_action_button.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Corrector mode: the word just said wrong, above the bar. The test waits
/// while the reader says the word again, then accepts it (marked right) or
/// skips it (stays wrong) and the test goes on.
class MushafTasmeeCorrectionCard extends ConsumerWidget {
  const MushafTasmeeCorrectionCard({super.key, required this.correction});

  final MushafWordCorrection correction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final status = ref.watch(
      mushafTasmeeSessionProvider.select((s) => s.status),
    );
    final notifier = ref.read(mushafTasmeeSessionProvider.notifier);
    final retry = status.wordRetry;
    final listening = retry == MushafWordRetry.listening;
    final mistake = palette.mistake.withValues(alpha: 1);
    final correct = palette.correct.withValues(alpha: 1);
    final surah = MushafEngine.surah(correction.surah);

    final hint = switch (correction.errorType) {
      'delete' => context.l10n.qSomethingIsMissingInThe,
      'insert' => context.l10n.qSomethingExtraInTheWord,
      _ => null,
    };

    return Material(
      color: palette.surface,
      elevation: 6,
      shadowColor: palette.ink.withValues(alpha: 0.3),
      borderRadius: BorderRadius.circular(context.corners.xl),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.insets.md,
          12.h,
          context.insets.md,
          context.insets.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppIcon(
                  HugeIcons.strokeRoundedAlertCircle,
                  size: 18.sp,
                  color: mistake,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    '${context.l10n.mistakeIn(correction.kind.title)}${hint == null ? '' : ' · $hint'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.titleSmall?.copyWith(
                      color: palette.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (surah != null)
                  Text(
                    '${surah.plainName} · ${AppDigits.of(correction.ayah)}',
                    style: context.textStyles.labelSmall?.copyWith(
                      color: palette.inkMuted,
                    ),
                  ),
              ],
            ),
            SizedBox(height: context.insets.sm),
            Center(
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.insets.md,
                  vertical: 2.h,
                ),
                decoration: BoxDecoration(
                  color: palette.mistake.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(context.corners.lg),
                ),
                child: Text(
                  correction.word,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: MushafAssets.hafsFont,
                    package: MushafAssets.package,
                    fontSize: 28.sp,
                    height: 1.7,
                    color: palette.ink,
                  ),
                ),
              ),
            ),
            if (_hasSounds) ...[
              SizedBox(height: 6.h),
              Text(
                [
                  if ((correction.expected ?? '').isNotEmpty)
                    context.l10n.expectedText(correction.expected ?? ''),
                  if ((correction.spoken ?? '').isNotEmpty)
                    context.l10n.spokenText(correction.spoken ?? ''),
                ].join('   ·   '),
                textAlign: TextAlign.center,
                style: context.textStyles.labelSmall?.copyWith(
                  color: palette.inkMuted,
                ),
              ),
            ],
            SizedBox(height: context.insets.sm),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _Feedback(
                key: ValueKey(retry),
                palette: palette,
                retry: retry,
                feedback: status.retryFeedback,
                correct: correct,
                mistake: mistake,
              ),
            ),
            SizedBox(height: context.insets.sm),
            Row(
              children: [
                Expanded(
                  child: MushafTasmeeActionButton(
                    palette: palette,
                    label: listening ? context.l10n.qListening2 : context.l10n.qRepeatTheWord,
                    icon: HugeIcons.strokeRoundedMic01,
                    busy: listening,
                    style: retry == MushafWordRetry.correct
                        ? MushafTasmeeActionStyle.tonal
                        : MushafTasmeeActionStyle.filled,
                    onTap: listening ? null : notifier.retryWord,
                  ),
                ),
                SizedBox(width: context.insets.sm),
                Expanded(
                  child: MushafTasmeeActionButton(
                    palette: palette,
                    label: context.l10n.qAccept,
                    icon: HugeIcons.strokeRoundedTick02,
                    style: retry == MushafWordRetry.correct
                        ? MushafTasmeeActionStyle.filled
                        : MushafTasmeeActionStyle.tonal,
                    onTap: retry == MushafWordRetry.correct
                        ? notifier.acceptWord
                        : null,
                  ),
                ),
                SizedBox(width: context.insets.sm),
                MushafTasmeeActionButton(
                  palette: palette,
                  label: context.l10n.qSkip,
                  style: MushafTasmeeActionStyle.plain,
                  onTap: listening ? null : notifier.skipWord,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  bool get _hasSounds =>
      (correction.expected ?? '').isNotEmpty ||
      (correction.spoken ?? '').isNotEmpty;
}

/// The line under the word: what to do, or how the last try went.
class _Feedback extends StatelessWidget {
  const _Feedback({
    super.key,
    required this.palette,
    required this.retry,
    required this.feedback,
    required this.correct,
    required this.mistake,
  });

  final MushafPalette palette;
  final MushafWordRetry retry;
  final MushafRetryFeedback? feedback;
  final Color correct;
  final Color mistake;

  @override
  Widget build(BuildContext context) {
    final fb = feedback;
    final (String text, Color color, AppIconData? icon) = switch (retry) {
      MushafWordRetry.none => (
        context.l10n.qTapRepeatTheWordThen,
        palette.inkMuted,
        null,
      ),
      MushafWordRetry.listening => (
        context.l10n.qSayTheWordNow,
        palette.brand,
        HugeIcons.strokeRoundedMic01,
      ),
      MushafWordRetry.correct => (
        context.l10n.qWellDoneSaidCorrectly,
        correct,
        HugeIcons.strokeRoundedCheckmarkCircle02,
      ),
      MushafWordRetry.incorrect => (
        fb == null
            ? context.l10n.qStillNotRightTryAgain
            : '${context.l10n.stillMistakeIn(fb.kind.title)}${fb.rule == null ? '' : ' (${fb.rule})'}',
        mistake,
        HugeIcons.strokeRoundedAlertCircle,
      ),
    };
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          AppIcon(icon, size: 16.sp, color: color),
          SizedBox(width: 4.w),
        ],
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: context.textStyles.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
