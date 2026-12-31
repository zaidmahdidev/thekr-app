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
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tasmee_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_accuracy_ring.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_action_button.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_mistake_tile.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_stat_tile.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// Opens the result of the test that just finished.
Future<void> showMushafTasmeeResult(
  BuildContext context,
  MushafTasmeeResult result,
) {
  return showMushafModal<void>(
    context,
    builder: (_) => MushafTasmeeResultSheet(result: result),
  );
}

/// The result of a test: the accuracy as a ring, the counts, and every
/// mistake (a tap shows its verse); then try the page again or go on to
/// the next one.
class MushafTasmeeResultSheet extends ConsumerWidget {
  const MushafTasmeeResultSheet({super.key, required this.result});

  final MushafTasmeeResult result;

  static const _maxListed = 60;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final page = ref.watch(mushafReaderProvider.select((s) => s.page));
    final notifier = ref.read(mushafTasmeeSessionProvider.notifier);
    final accuracy = result.accuracy;
    final hasNext = page < MushafEngine.pageCount;

    void retry() {
      notifier.retry();
      Navigator.of(context).maybePop();
    }

    void next() {
      mushafGoToPage(ref, page + 1, animate: true);
      Navigator.of(context).maybePop();
    }

    return MushafSheet(
      title: context.l10n.qRecitationResult,
      subtitle: context.l10n.pageNumber(AppDigits.of(page)),
      footer: Row(
        children: [
          Expanded(
            child: MushafTasmeeActionButton(
              palette: palette,
              label: context.l10n.tasmeeAgain,
              icon: HugeIcons.strokeRoundedRepeat,
              onTap: retry,
            ),
          ),
          if (hasNext) ...[
            SizedBox(width: context.insets.sm),
            Expanded(
              child: MushafTasmeeActionButton(
                palette: palette,
                label: context.l10n.qNextPage,
                icon: HugeIcons.strokeRoundedArrowRight01,
                style: MushafTasmeeActionStyle.filled,
                onTap: next,
              ),
            ),
          ],
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!result.matched)
            _noMatch(context, palette)
          else ...[
            SizedBox(height: context.insets.sm),
            if (accuracy != null)
              Center(
                child: MushafTasmeeAccuracyRing(
                  palette: palette,
                  accuracy: accuracy,
                ),
              ),
            SizedBox(height: context.insets.md),
            Text(
              _verdict(accuracy),
              textAlign: TextAlign.center,
              style: context.textStyles.titleMedium?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: context.insets.md),
            _counts(context, palette),
            SizedBox(height: context.insets.lg),
            if (result.mistakes.isEmpty)
              _clean(context, palette)
            else ...[
              Text(
                context.l10n.qMistakes2,
                style: context.textStyles.labelLarge?.copyWith(
                  color: palette.inkMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: context.insets.sm),
              for (final m in result.mistakes.take(_maxListed)) ...[
                MushafTasmeeMistakeTile(
                  palette: palette,
                  mistake: m,
                  onTap: _verseOf(m) == null
                      ? null
                      : () {
                          mushafGoToAyah(ref, _verseOf(m)!);
                          Navigator.of(context).maybePop();
                        },
                ),
                SizedBox(height: context.insets.sm),
              ],
            ],
          ],
          SizedBox(height: context.insets.sm),
          Text(
            context.l10n.qAutomaticCorrectionCanBeWrong,
            textAlign: TextAlign.center,
            style: context.textStyles.labelSmall?.copyWith(
              color: palette.inkMuted,
            ),
          ),
        ],
      ),
    );
  }

  static int? _verseOf(MushafTasmeeMistake m) {
    if (m.surah == null || m.ayah == null) return null;
    return MushafEngine.ayahOf(m.surah!, m.ayah!)?.uq;
  }

  static String _verdict(double? accuracy) {
    if (accuracy == null) return AppLanguage.l10n.qRecitationComplete;
    if (accuracy >= 0.95) return AppLanguage.l10n.qMashaAllahPerfectlyMemorised;
    if (accuracy >= 0.8) return AppLanguage.l10n.qWellDoneAFewMistakes;
    if (accuracy >= 0.5) return AppLanguage.l10n.qGoodReviewTheMarkedPlaces;
    return AppLanguage.l10n.qThePageNeedsReview;
  }

  Widget _counts(BuildContext context, MushafPalette palette) {
    final correct = palette.correct.withValues(alpha: 1);
    final mistake = palette.mistake.withValues(alpha: 1);
    final kinds = [
      for (final k in MushafTasmeeMistakeKind.values)
        if ((result.kinds[k] ?? 0) > 0) k,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: MushafTasmeeStatTile(
                palette: palette,
                icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                value: result.correctWords,
                label: context.l10n.qCorrectWords,
                color: correct,
              ),
            ),
            SizedBox(width: context.insets.sm),
            Expanded(
              child: MushafTasmeeStatTile(
                palette: palette,
                icon: HugeIcons.strokeRoundedAlertCircle,
                value: result.wrongWords,
                label: context.l10n.qWordsWithMistakes,
                color: mistake,
              ),
            ),
          ],
        ),
        if (kinds.isNotEmpty) ...[
          SizedBox(height: context.insets.sm),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: context.insets.sm,
            runSpacing: 6.h,
            children: [
              for (final k in kinds)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: mushafTasmeeKindColor(
                      palette,
                      k,
                    ).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(context.corners.xl),
                  ),
                  child: Text(
                    '${k.title} ${AppDigits.of(result.kinds[k]!)}',
                    style: context.textStyles.labelMedium?.copyWith(
                      color: mushafTasmeeKindColor(palette, k),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _clean(BuildContext context, MushafPalette palette) {
    final correct = palette.correct.withValues(alpha: 1);
    return Container(
      padding: EdgeInsets.all(context.insets.md),
      decoration: BoxDecoration(
        color: correct.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(context.corners.lg),
      ),
      child: Row(
        children: [
          AppIcon(
            HugeIcons.strokeRoundedCheckmarkBadge01,
            size: 24.sp,
            color: correct,
          ),
          SizedBox(width: context.insets.sm),
          Expanded(
            child: Text(
              context.l10n.qWellDoneNoMistakesIn,
              style: context.textStyles.titleSmall?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _noMatch(BuildContext context, MushafPalette palette) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.insets.lg),
      child: Column(
        children: [
          Container(
            width: 64.w,
            height: 64.w,
            decoration: BoxDecoration(
              color: palette.card,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: AppIcon(
                HugeIcons.strokeRoundedMicOff01,
                size: 30.sp,
                color: palette.inkMuted,
              ),
            ),
          ),
          SizedBox(height: context.insets.md),
          Text(
            context.l10n.qWeCouldNotCheckThe,
            style: context.textStyles.titleMedium?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            result.message ?? '',
            textAlign: TextAlign.center,
            style: context.textStyles.bodyMedium?.copyWith(
              color: palette.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
