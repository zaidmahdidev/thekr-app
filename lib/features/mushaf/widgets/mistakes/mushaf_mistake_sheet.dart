import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_mistake.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_mistakes_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_stepper.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_button.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Marks a mistake on [word], as a teacher marks it in pencil: what went
/// wrong, how many times, and a note if wanted. A word already marked opens
/// with its mark, to change it or erase it.
Future<void> showMushafMistakeSheet(BuildContext context, MushafWord word) {
  return showMushafModal<void>(
    context,
    builder: (_) => _MistakeSheet(word: word),
  );
}

class _MistakeSheet extends ConsumerStatefulWidget {
  const _MistakeSheet({required this.word});

  final MushafWord word;

  @override
  ConsumerState<_MistakeSheet> createState() => _MistakeSheetState();
}

class _MistakeSheetState extends ConsumerState<_MistakeSheet> {
  late final MushafMistake? _existing = ref.read(
    mushafMistakesProvider,
  )[MushafMistake.keyOf(widget.word.ayahUq, widget.word.number)];
  late MushafMistakeKind _kind = _existing?.kind ?? MushafMistakeKind.haraka;
  late int _count = _existing?.count ?? 1;
  late final TextEditingController _note = TextEditingController(
    text: _existing?.note ?? '',
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    ref
        .read(mushafMistakesProvider.notifier)
        .save(
          MushafMistake(
            ayahUq: widget.word.ayahUq,
            word: widget.word.number,
            kind: _kind,
            count: _count,
            note: _note.text.trim(),
            updatedAt: DateTime.now(),
          ),
        );
    // Marked while the marks are hidden: show them, or it seems lost.
    if (!ref.read(mushafShowMistakesProvider)) {
      ref.read(mushafShowMistakesProvider.notifier).set(true);
    }
    Navigator.of(context).pop();
  }

  void _erase() {
    ref
        .read(mushafMistakesProvider.notifier)
        .remove(widget.word.ayahUq, widget.word.number);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final w = widget.word;
    final surah = MushafEngine.surah(w.surah)?.plainName ?? '';

    return MushafSheet(
      title: _existing == null ? context.l10n.qMistakeMark : context.l10n.qEditTheMark,
      subtitle:
          context.l10n.wordSurahAyah(AppDigits.of(w.number), surah, AppDigits.of(w.ayah)),
      footer: _existing == null
          ? MushafButton(
              label: context.l10n.qPlaceTheMark,
              icon: HugeIcons.strokeRoundedPencil,
              onPressed: _save,
            )
          : Row(
              children: [
                Expanded(
                  child: MushafButton(
                    kind: MushafButtonKind.secondary,
                    label: context.l10n.qClearIt,
                    icon: HugeIcons.strokeRoundedEraser,
                    onPressed: _erase,
                  ),
                ),
                SizedBox(width: context.insets.sm),
                Expanded(
                  child: MushafButton(label: context.l10n.qSave, onPressed: _save),
                ),
              ],
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Label(palette: palette, text: context.l10n.qMistakeType),
          Wrap(
            spacing: context.insets.sm,
            runSpacing: context.insets.sm,
            children: [
              for (final k in MushafMistakeKind.values)
                _KindChip(
                  palette: palette,
                  kind: k,
                  selected: k == _kind,
                  onTap: () => setState(() => _kind = k),
                ),
            ],
          ),
          SizedBox(height: context.insets.md),
          MushafStepper(
            palette: palette,
            title: context.l10n.qTimes,
            value: _count,
            min: 1,
            max: 9,
            format: (v) => context.l10n.timesCount(v),
            onChanged: (v) => setState(() => _count = v),
          ),
          SizedBox(height: context.insets.md),
          TextField(
            controller: _note,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            cursorColor: palette.brand,
            style: context.textStyles.bodyLarge?.copyWith(
              color: palette.ink,
              height: 1.6,
            ),
            decoration: InputDecoration(
              hintText: context.l10n.qNoteOptional,
              hintStyle: context.textStyles.bodyMedium?.copyWith(
                color: palette.inkMuted,
              ),
              filled: true,
              fillColor: palette.card,
              contentPadding: EdgeInsets.all(context.insets.md),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(context.corners.lg),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(context.corners.lg),
                borderSide: BorderSide(color: palette.brand, width: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.palette, required this.text});

  final MushafPalette palette;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.insets.sm),
      child: Text(
        text,
        style: context.textStyles.labelLarge?.copyWith(
          color: palette.inkMuted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({
    required this.palette,
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final MushafPalette palette;
  final MushafMistakeKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.xl);
    return Material(
      color: selected ? palette.brand : palette.card,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          child: Text(
            kind.title,
            style: context.textStyles.labelLarge?.copyWith(
              color: selected ? palette.onBrand : palette.ink,
              fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
