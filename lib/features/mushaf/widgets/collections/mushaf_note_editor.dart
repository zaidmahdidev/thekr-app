import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_collections_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_collection_format.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_confirm_dialog.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_button.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Opens the note of a verse in the reader's sheet. It is saved with «حفظ»
/// only; leaving with an unsaved edit asks first.
Future<void> showMushafNoteEditor(BuildContext context, int ayahUq) {
  return showMushafModal<void>(
    context,
    builder: (_) => MushafNoteEditor(ayahUq: ayahUq),
  );
}

class MushafNoteEditor extends ConsumerStatefulWidget {
  const MushafNoteEditor({super.key, required this.ayahUq});

  final int ayahUq;

  @override
  ConsumerState<MushafNoteEditor> createState() => _MushafNoteEditorState();
}

class _MushafNoteEditorState extends ConsumerState<MushafNoteEditor> {
  late final TextEditingController _text;

  /// The note as saved, to tell an edit from what is already kept.
  late String _saved;

  @override
  void initState() {
    super.initState();
    _saved = ref.read(mushafNotesProvider)[widget.ayahUq]?.text ?? '';
    _text = TextEditingController(text: _saved);
  }

  /// There is something to save: text, and not what is already kept.
  bool get _dirty =>
      _text.text.trim().isNotEmpty && _text.text.trim() != _saved.trim();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// Saved only here, when the user asks.
  void _save() {
    if (!_dirty) return;
    ref.read(mushafNotesProvider.notifier).setNote(widget.ayahUq, _text.text);
    _close();
  }

  /// Closes without the unsaved-edit question: the guard is rebuilt as
  /// clean first, then the sheet pops after that frame.
  void _close() {
    setState(() => _saved = _text.text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  /// Leaving with an unsaved edit asks first, so nothing is lost by a swipe.
  Future<void> _leave() async {
    final ok = await showMushafConfirm(
      context,
      title: context.l10n.qDiscardChanges,
      message: context.l10n.qTheNoteIsNotSaved,
      confirmLabel: context.l10n.qDiscard,
    );
    if (ok && mounted) _close();
  }

  Future<void> _delete() async {
    final ok = await showMushafConfirm(context, title: context.l10n.qDeleteTheNote);
    if (!ok || !mounted) return;
    ref.read(mushafNotesProvider.notifier).deleteNote(widget.ayahUq);
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final note = ref.watch(mushafNotesProvider.select((n) => n[widget.ayahUq]));
    final hasNote = note != null;
    final ayah = MushafEngine.ayah(widget.ayahUq);

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: MushafSheet(
        title: context.l10n.qNote,
        subtitle: ayah == null
            ? null
            : note == null
            ? MushafCollectionFormat.verseRef(ayah)
            : '${MushafCollectionFormat.verseRef(ayah)} · ${MushafCollectionFormat.stamp(note.updatedAt)}',
        actions: [
          if (hasNote)
            IconButton(
              tooltip: context.l10n.qDeleteNote,
              onPressed: _delete,
              icon: AppIcon(
                HugeIcons.strokeRoundedDelete02,
                size: 20.sp,
                color: context.colors.error,
              ),
            ),
        ],
        footer: MushafButton(label: context.l10n.qSave, onPressed: _dirty ? _save : null),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (ayah != null) ...[
              Container(
                constraints: BoxConstraints(maxHeight: 110.h),
                padding: EdgeInsets.all(context.insets.sm + 4.w),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(context.corners.lg),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    ayah.text,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: MushafAssets.hafsFont,
                      package: MushafAssets.package,
                      fontSize: 19.sp,
                      height: 1.9,
                      color: palette.ink,
                    ),
                  ),
                ),
              ),
              SizedBox(height: context.insets.sm),
            ],
            TextField(
              controller: _text,
              autofocus: !hasNote,
              minLines: 4,
              maxLines: 8,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              keyboardType: TextInputType.multiline,
              cursorColor: palette.brand,
              style: context.textStyles.bodyLarge?.copyWith(
                color: palette.ink,
                height: 1.7,
              ),
              decoration: InputDecoration(
                hintText: context.l10n.qWriteYourReflectionOrA,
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
      ),
    );
  }
}
