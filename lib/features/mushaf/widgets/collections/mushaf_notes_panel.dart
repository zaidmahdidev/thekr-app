import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_collections_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_note_card.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_note_editor.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_swipe_background.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// All verse notes, newest edit first. Tap jumps to the verse, the pencil
/// edits, a swipe deletes (with undo).
class MushafNotesPanel extends ConsumerWidget {
  const MushafNotesPanel({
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
    final notes = ref.watch(mushafNotesProvider).values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    if (notes.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(context.insets.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(
                HugeIcons.strokeRoundedNote01,
                size: 44.sp,
                color: palette.accent.withValues(alpha: 0.7),
              ),
              SizedBox(height: context.insets.md),
              Text(
                context.l10n.qNoNotesYet,
                style: context.textStyles.titleSmall?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                context.l10n.qLongPressAVerseThen,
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

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        context.insets.md,
        context.insets.md,
        context.insets.md,
        90.h,
      ),
      itemCount: notes.length,
      separatorBuilder: (_, _) => SizedBox(height: context.insets.sm),
      itemBuilder: (context, i) {
        final note = notes[i];
        return Dismissible(
          key: ValueKey('note:${note.ayahUq}'),
          direction: DismissDirection.endToStart,
          background: MushafSwipeBackground(label: context.l10n.commonDelete, palette: palette),
          onDismissed: (_) {
            final notifier = ref.read(mushafNotesProvider.notifier);
            final removed = notifier.deleteNote(note.ayahUq);
            if (removed == null) return;
            onUndoable(context.l10n.qNoteDeleted, () => notifier.restoreNote(removed));
          },
          child: MushafNoteCard(
            note: note,
            palette: palette,
            onTap: () => onJump(note.ayahUq),
            onEdit: () {
              showMushafNoteEditor(context, note.ayahUq);
            },
          ),
        );
      },
    );
  }
}
