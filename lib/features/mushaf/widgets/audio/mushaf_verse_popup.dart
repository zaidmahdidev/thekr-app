import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_surah_picker.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_ayah_picker_panel.dart';

/// Small card that rises just above the player with the verses of the
/// recited surah (the current one marked, filterable by number or words);
/// the surah name on top switches to another surah. Returns the verse's uq.
Future<int?> showMushafVersePopup(
  BuildContext context, {
  required MushafPalette palette,
  required int currentUq,
  required double bottomOffset,
}) {
  return showGeneralDialog<int>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'إغلاق',
    barrierColor: palette.ink.withValues(alpha: 0.25),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, _, _) => _VersePopup(
      palette: palette,
      currentUq: currentUq,
      bottomOffset: bottomOffset,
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
  });

  final MushafPalette palette;
  final int currentUq;
  final double bottomOffset;

  @override
  State<_VersePopup> createState() => _VersePopupState();
}

class _VersePopupState extends State<_VersePopup> {
  late int _surah = MushafEngine.ayah(widget.currentUq)?.surah ?? 1;

  Future<void> _changeSurah() async {
    final picked = await showMushafSurahPicker(
      context,
      title: 'اختر السورة',
      initial: _surah,
    );
    if (picked != null && mounted) setState(() => _surah = picked);
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final surah = MushafEngine.surah(_surah);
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
                                      'سورة ${surah?.plainName ?? ''}',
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
                        IconButton(
                          tooltip: 'إغلاق',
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
                  if (surah != null)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        context.insets.sm,
                        0,
                        context.insets.sm,
                        context.insets.sm,
                      ),
                      child: MushafAyahPickerPanel(
                        key: ValueKey(_surah),
                        surah: surah,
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
