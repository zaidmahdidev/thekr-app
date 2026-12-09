import 'dart:async';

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
  Timer? _debounce;

  /// Set once deleted, so the close-time save does not bring it back.
  bool _deleted = false;

  /// Delete needs a second tap: no silent loss of a note.
  bool _confirmDelete = false;

  @override
  void initState() {
    super.initState();
    _text = TextEditingController(
      text: ref.read(mushafNotesProvider)[widget.ayahUq]?.text ?? '',
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _save() {
    _debounce?.cancel();
    if (_deleted) return;
    ref.read(mushafNotesProvider.notifier).setNote(widget.ayahUq, _text.text);
  }

  void _onChanged(String _) {
    if (_confirmDelete) setState(() => _confirmDelete = false);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _save);
    setState(() {});
  }

  void _delete() {
    if (!_confirmDelete) {
      setState(() => _confirmDelete = true);
      return;
    }
    _debounce?.cancel();
    _deleted = true;
    ref.read(mushafNotesProvider.notifier).deleteNote(widget.ayahUq);
    Navigator.of(context).pop();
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
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _save();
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
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            child: TextButton.icon(
                              key: ValueKey(_confirmDelete),
                              onPressed: _delete,
                              style: TextButton.styleFrom(
                                foregroundColor: context.colors.error,
                                backgroundColor: _confirmDelete
                                    ? context.colors.error.withValues(
                                        alpha: 0.12,
                                      )
                                    : null,
                              ),
                              icon: AppIcon(
                                HugeIcons.strokeRoundedDelete02,
                                size: 18.sp,
                                color: context.colors.error,
                              ),
                              label: Text(
                                _confirmDelete ? 'تأكيد الحذف' : 'حذف',
                                style: context.textStyles.labelLarge?.copyWith(
                                  color: context.colors.error,
                                  fontWeight: FontWeight.w700,
                                ),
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
                      onChanged: _onChanged,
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
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Text(
                              _text.text.trim().isEmpty
                                  ? 'الملاحظة الفارغة لا تُحفظ'
                                  : 'تُحفظ تلقائياً',
                              key: ValueKey(_text.text.trim().isEmpty),
                              style: context.textStyles.labelSmall?.copyWith(
                                color: palette.inkMuted,
                              ),
                            ),
                          ),
                        ),
                        FilledButton(
                          onPressed: () {
                            Navigator.of(context).maybePop();
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: palette.brand,
                            foregroundColor: palette.onBrand,
                            padding: EdgeInsets.symmetric(
                              horizontal: context.insets.lg,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                context.corners.lg,
                              ),
                            ),
                          ),
                          child: Text(
                            'تم',
                            style: context.textStyles.titleSmall?.copyWith(
                              color: palette.onBrand,
                              fontWeight: FontWeight.w700,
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
