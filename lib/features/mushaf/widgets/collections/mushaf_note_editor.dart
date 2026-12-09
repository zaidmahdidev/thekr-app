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

/// Opens the note of a verse in a sheet. The note saves itself as the user
/// types and when the sheet closes, however it is closed.
Future<void> showMushafNoteEditor(BuildContext context, int ayahUq) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.32),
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
      title: 'تجاهل التعديلات؟',
      message: 'لم تُحفظ الملاحظة بعد.',
      confirmLabel: 'تجاهل',
    );
    if (ok && mounted) _close();
  }

  Future<void> _delete() async {
    final ok = await showMushafConfirm(context, title: 'حذف الملاحظة؟');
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
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final radius = Radius.circular(context.corners.xl);

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 120),
          padding: EdgeInsets.only(bottom: keyboard),
          child: Container(
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.vertical(top: radius),
              boxShadow: context.shadows.medium,
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  context.insets.md,
                  context.insets.sm,
                  context.insets.md,
                  context.insets.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: palette.ink.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(
                            context.corners.sm,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: context.insets.sm),
                    Row(
                      children: [
                        AppIcon(
                          HugeIcons.strokeRoundedNoteEdit,
                          size: 22.sp,
                          color: palette.brand,
                        ),
                        SizedBox(width: context.insets.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ملاحظة',
                                style: context.textStyles.titleMedium?.copyWith(
                                  color: palette.ink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (ayah != null)
                                Text(
                                  note == null
                                      ? MushafCollectionFormat.verseRef(ayah)
                                      : '${MushafCollectionFormat.verseRef(ayah)} · ${MushafCollectionFormat.stamp(note.updatedAt)}',
                                  style: context.textStyles.labelMedium
                                      ?.copyWith(color: palette.inkMuted),
                                ),
                            ],
                          ),
                        ),
                        if (hasNote)
                          TextButton.icon(
                            onPressed: _delete,
                            style: TextButton.styleFrom(
                              foregroundColor: context.colors.error,
                            ),
                            icon: AppIcon(
                              HugeIcons.strokeRoundedDelete02,
                              size: 18.sp,
                              color: context.colors.error,
                            ),
                            label: Text(
                              'حذف',
                              style: context.textStyles.labelLarge?.copyWith(
                                color: context.colors.error,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (ayah != null) ...[
                      SizedBox(height: context.insets.sm),
                      Container(
                        constraints: BoxConstraints(maxHeight: 120.h),
                        padding: EdgeInsets.all(context.insets.sm + 4.w),
                        decoration: BoxDecoration(
                          color: palette.card,
                          borderRadius: BorderRadius.circular(
                            context.corners.lg,
                          ),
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
                    ],
                    SizedBox(height: context.insets.sm),
                    TextField(
                      controller: _text,
                      autofocus: !hasNote,
                      minLines: 4,
                      maxLines: 10,
                      onChanged: (_) => setState(() {}),
                      textCapitalization: TextCapitalization.sentences,
                      keyboardType: TextInputType.multiline,
                      cursorColor: palette.brand,
                      style: context.textStyles.bodyLarge?.copyWith(
                        color: palette.ink,
                        height: 1.7,
                      ),
                      decoration: InputDecoration(
                        hintText: 'اكتب تدبّرك أو فائدة عن هذه الآية...',
                        hintStyle: context.textStyles.bodyMedium?.copyWith(
                          color: palette.inkMuted,
                        ),
                        filled: true,
                        fillColor: palette.card,
                        contentPadding: EdgeInsets.all(context.insets.md),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            context.corners.lg,
                          ),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            context.corners.lg,
                          ),
                          borderSide: BorderSide(
                            color: palette.brand,
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: context.insets.sm),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: _dirty ? _save : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.brand,
                              foregroundColor: palette.onBrand,
                              disabledBackgroundColor: palette.brand.withValues(
                                alpha: 0.3,
                              ),
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  context.corners.lg,
                                ),
                              ),
                            ),
                            child: Text(
                              'حفظ',
                              style: context.textStyles.titleSmall?.copyWith(
                                color: palette.onBrand,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
