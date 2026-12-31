import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_surah_picker.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_ayah_picker_panel.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Small card that rises just above the player with the verses of the
/// recited surah (the current one marked, filterable by number or words);
/// the surah name on top switches to another surah. Returns the verse's uq.
Future<int?> showMushafVersePopup(
  BuildContext context, {
  required MushafPalette palette,
  required int currentUq,
  required double bottomOffset,
  int? fromUq,
  int? toUq,
}) {
  return showGeneralDialog<int>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.commonClose,
    barrierColor: palette.ink.withValues(alpha: 0.25),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, _, _) => _VersePopup(
      palette: palette,
      currentUq: currentUq,
      bottomOffset: bottomOffset,
      fromUq: fromUq,
      toUq: toUq,
    ),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _VersePopup extends StatefulWidget {
  const _VersePopup({
    required this.palette,
    required this.currentUq,
    required this.bottomOffset,
    this.fromUq,
    this.toUq,
  });

  final MushafPalette palette;
  final int currentUq;
  final double bottomOffset;

  /// The passage being recited; when it runs across surahs the popup opens
  /// on all its verses, not only the current surah's.
  final int? fromUq;
  final int? toUq;

  @override
  State<_VersePopup> createState() => _VersePopupState();
}

class _VersePopupState extends State<_VersePopup> {
  late final List<MushafAyah> _passage = [
    if (widget.fromUq != null && widget.toUq != null)
      for (var uq = widget.fromUq!; uq <= widget.toUq!; uq++)
        ?MushafEngine.ayah(uq),
  ];

  /// The passage spans several surahs, so it gets its own list.
  late final bool _hasPassage = _passage.map((a) => a.surah).toSet().length > 1;

  /// The surah listed, or null for the whole passage.
  late int? _surah = _hasPassage
      ? null
      : MushafEngine.ayah(widget.currentUq)?.surah ?? 1;

  String _passageTitle() {
    String ref(MushafAyah a) =>
        '${MushafEngine.surah(a.surah)?.plainName ?? ''} ${AppDigits.of(a.number)}';
    return '${ref(_passage.first)} ← ${ref(_passage.last)}';
  }

  Future<void> _changeSurah() async {
    final picked = await showMushafSurahPicker(
      context,
      title: context.l10n.qChooseTheSurah,
      initial: _surah ?? MushafEngine.ayah(widget.currentUq)?.surah ?? 1,
    );
    if (picked != null && mounted) setState(() => _surah = picked);
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final surah = _surah == null ? null : MushafEngine.surah(_surah!);
    final current = MushafEngine.ayah(widget.currentUq);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.insets.md,
          context.insets.md,
          context.insets.md,
          // Above the player; above the keyboard while filtering.
          keyboard > 0 ? keyboard + context.insets.sm : widget.bottomOffset,
        ),
        child: LayoutBuilder(
          builder: (context, box) => Align(
            alignment: Alignment.bottomCenter,
            child: Material(
              color: palette.surface,
              elevation: 8,
              shadowColor: palette.ink.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(context.corners.xl),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      context.insets.sm,
                      context.insets.sm,
                      context.insets.sm,
                      0,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: _changeSurah,
                            borderRadius: BorderRadius.circular(
                              context.corners.md,
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.insets.sm,
                                vertical: 6.h,
                              ),
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      surah == null
                                          ? _passageTitle()
                                          : context.l10n.surahTitle(surah.displayName),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.textStyles.titleSmall
                                          ?.copyWith(
                                            color: palette.ink,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  AppIcon(
                                    HugeIcons.strokeRoundedArrowDown01,
                                    size: 16.sp,
                                    color: palette.brand,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Back to the passage after browsing a surah.
                        if (_hasPassage && _surah != null)
                          TextButton(
                            onPressed: () => setState(() => _surah = null),
                            child: Text(
                              context.l10n.qPassage,
                              style: context.textStyles.labelLarge?.copyWith(
                                color: palette.brand,
                              ),
                            ),
                          ),
                        IconButton(
                          tooltip: context.l10n.commonClose,
                          onPressed: () => Navigator.of(context).pop(),
                          icon: AppIcon(
                            HugeIcons.strokeRoundedCancel01,
                            size: 20.sp,
                            color: palette.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (surah != null || _hasPassage)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        context.insets.sm,
                        0,
                        context.insets.sm,
                        context.insets.sm,
                      ),
                      child: MushafAyahPickerPanel(
                        key: ValueKey(_surah ?? 'passage'),
                        surah: surah,
                        ayahs: surah == null ? _passage : null,
                        currentUq: surah == null ? widget.currentUq : null,
                        palette: palette,
                        current: current?.surah == _surah
                            ? current?.number
                            : null,
                        onAyah: (ayah) => Navigator.of(context).pop(ayah.uq),
                        // What is left above the player once the surah row,
                        // the filter box and the paddings are placed.
                        maxListHeight: box.maxHeight - 150.h,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
