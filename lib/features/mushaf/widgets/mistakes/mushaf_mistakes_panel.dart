import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_mistake.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_mistakes_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_switch.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_swipe_background.dart';
import 'package:thekr_app/features/mushaf/widgets/mistakes/mushaf_mistake_card.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// The mistakes marked in pencil, verse by verse in Mushaf order, to revise
/// before reciting. Tap goes to the verse, a swipe erases its marks (with
/// undo), and a switch hides the marks on the pages for plain reading.
class MushafMistakesPanel extends ConsumerWidget {
  const MushafMistakesPanel({
    super.key,
    required this.palette,
    required this.onJump,
    required this.onUndoable,
  });

  final MushafPalette palette;
  final ValueChanged<int> onJump;
  final void Function(String message, VoidCallback undo) onUndoable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(mushafMistakesProvider).values;
    final byVerse = <int, List<MushafMistake>>{};
    for (final m in all) {
      (byVerse[m.ayahUq] ??= []).add(m);
    }
    final verses = byVerse.keys.toList()..sort();
    for (final list in byVerse.values) {
      list.sort((a, b) => a.word.compareTo(b.word));
    }

    if (verses.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(context.insets.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(
                HugeIcons.strokeRoundedPencil,
                size: 44.sp,
                color: palette.inkMuted.withValues(alpha: 0.7),
              ),
              SizedBox(height: context.insets.md),
              Text(
                context.l10n.qNoMarkedMistakes,
                style: context.textStyles.titleSmall?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                context.l10n.qLongPressAVerseThen2,
                textAlign: TextAlign.center,
                style: context.textStyles.bodySmall?.copyWith(
                  color: palette.inkMuted,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final shown = ref.watch(mushafShowMistakesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Shown on the pages, or hidden for plain reading.
        Padding(
          padding: EdgeInsets.fromLTRB(
            context.insets.md,
            context.insets.sm,
            context.insets.md,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.qShowThemOnThePages,
                  style: context.textStyles.labelLarge?.copyWith(
                    color: palette.ink,
                  ),
                ),
              ),
              MushafSwitch(
                value: shown,
                onChanged: ref.read(mushafShowMistakesProvider.notifier).set,
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(
              context.insets.md,
              context.insets.sm,
              context.insets.md,
              90.h,
            ),
            itemCount: verses.length,
            separatorBuilder: (_, _) => SizedBox(height: context.insets.sm),
            itemBuilder: (context, i) {
              final uq = verses[i];
              return Dismissible(
                key: ValueKey('mistakes:$uq'),
                direction: DismissDirection.endToStart,
                background: MushafSwipeBackground(
                  label: context.l10n.qClear,
                  palette: palette,
                ),
                onDismissed: (_) {
                  final notifier = ref.read(mushafMistakesProvider.notifier);
                  final removed = notifier.removeVerse(uq);
                  if (removed.isEmpty) return;
                  onUndoable(
                    context.l10n.qTheVerseSMarksWere,
                    () => notifier.restore(removed),
                  );
                },
                child: MushafMistakeCard(
                  ayahUq: uq,
                  mistakes: byVerse[uq]!,
                  palette: palette,
                  onTap: () => onJump(uq),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
