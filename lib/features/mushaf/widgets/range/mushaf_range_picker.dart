import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_surah_picker.dart';
import 'package:thekr_app/features/mushaf/widgets/range/mushaf_ayah_number_sheet.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// A passage, from one verse to another, in one small card: each end is a
/// surah and a verse number, each changed with a tap (the surah from the
/// list, the number from a grid). Under it, quick choices: the verse alone,
/// its page, its whole surah. The end never comes before the start.
class MushafRangePicker extends StatelessWidget {
  const MushafRangePicker({
    super.key,
    required this.palette,
    required this.fromUq,
    required this.toUq,
    required this.onChanged,
    this.anchorUq,
  });

  final MushafPalette palette;

  /// The verse the passage was opened from: the quick choices are its
  /// verse, page and surah (by default the start).
  final int? anchorUq;
  final int fromUq;
  final int toUq;

  /// The new start and end (unique numbers, start ≤ end).
  final void Function(int fromUq, int toUq) onChanged;

  static int _endOfSurah(int surah) {
    final info = MushafEngine.surah(surah);
    return info == null
        ? 0
        : MushafEngine.ayahOf(surah, info.ayahCount)?.uq ?? 0;
  }

  void _set(int from, int to, {required bool movedStart}) {
    if (to < from) {
      // Moving the start past the end takes the end to that surah's end;
      // moving the end before the start brings the start with it.
      if (movedStart) {
        to = _endOfSurah(MushafEngine.ayah(from)?.surah ?? 1);
      } else {
        from = to;
      }
    }
    onChanged(from, to);
  }

  Future<void> _pickSurah(BuildContext context, {required bool start}) async {
    final current = MushafEngine.ayah(start ? fromUq : toUq);
    final picked = await showMushafSurahPicker(
      context,
      title: start ? context.l10n.qFromSurah : context.l10n.qToSurah,
      initial: current?.surah ?? 1,
    );
    if (picked == null) return;
    if (start) {
      final first = MushafEngine.ayahOf(picked, 1)?.uq;
      if (first != null) _set(first, toUq, movedStart: true);
    } else {
      final last = _endOfSurah(picked);
      if (last > 0) _set(fromUq, last, movedStart: false);
    }
  }

  Future<void> _pickNumber(BuildContext context, {required bool start}) async {
    final current = MushafEngine.ayah(start ? fromUq : toUq);
    if (current == null) return;
    final first = MushafEngine.ayah(fromUq);
    final picked = await showMushafAyahNumberSheet(
      context,
      title: start ? context.l10n.qFromVerse : context.l10n.qToVerse,
      surah: current.surah,
      selected: current.number,
      // The end, in the start's surah, comes after the start.
      min: !start && first != null && first.surah == current.surah
          ? first.number
          : 1,
    );
    if (picked == null) return;
    final uq = MushafEngine.ayahOf(current.surah, picked)?.uq;
    if (uq == null) return;
    start
        ? _set(uq, toUq, movedStart: true)
        : _set(fromUq, uq, movedStart: false);
  }

  @override
  Widget build(BuildContext context) {
    final anchor = MushafEngine.ayah(anchorUq ?? fromUq);
    if (anchor == null) return const SizedBox.shrink();
    final page = MushafEngine.ayahsOfPage(anchor.page);
    final surah = MushafEngine.ayahsOfSurah(anchor.surah);

    final presets = <(String, int, int)>[
      (context.l10n.qVerse, anchor.uq, anchor.uq),
      if (page.isNotEmpty) (context.l10n.qPage, page.first.uq, page.last.uq),
      if (surah.isNotEmpty) (context.l10n.qSurah, surah.first.uq, surah.last.uq),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(context.corners.lg),
          ),
          child: Column(
            children: [
              _End(
                palette: palette,
                label: context.l10n.qFrom,
                uq: fromUq,
                onSurah: () => _pickSurah(context, start: true),
                onNumber: () => _pickNumber(context, start: true),
              ),
              Divider(
                height: 1,
                indent: context.insets.md,
                endIndent: context.insets.md,
                color: palette.frame.withValues(alpha: 0.12),
              ),
              _End(
                palette: palette,
                label: context.l10n.qTo,
                uq: toUq,
                onSurah: () => _pickSurah(context, start: false),
                onNumber: () => _pickNumber(context, start: false),
              ),
            ],
          ),
        ),
        SizedBox(height: context.insets.sm),
        Row(
          children: [
            for (final (label, a, b) in presets)
              Padding(
                padding: EdgeInsetsDirectional.only(end: 6.w),
                child: _Preset(
                  palette: palette,
                  label: label,
                  selected: a == fromUq && b == toUq,
                  onTap: () => onChanged(a, b),
                ),
              ),
            const Spacer(),
            Text(
              _count(toUq - fromUq + 1),
              style: context.textStyles.labelMedium?.copyWith(
                color: palette.inkMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static String _count(int n) => n == 1
      ? AppLanguage.l10n.qOneVerse
      : n == 2
      ? AppLanguage.l10n.qTwoVerses
      : '${AppDigits.of(n)} ${n <= 10 ? 'آيات' : 'آية'}';
}

/// One end of the passage: «من» or «إلى», its surah, its verse number.
class _End extends StatelessWidget {
  const _End({
    required this.palette,
    required this.label,
    required this.uq,
    required this.onSurah,
    required this.onNumber,
  });

  final MushafPalette palette;
  final String label;
  final int uq;
  final VoidCallback onSurah;
  final VoidCallback onNumber;

  @override
  Widget build(BuildContext context) {
    final ayah = MushafEngine.ayah(uq);
    final surah = ayah == null ? null : MushafEngine.surah(ayah.surah);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.insets.sm,
        vertical: 6.h,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 34.w,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: context.textStyles.labelLarge?.copyWith(
                color: palette.inkMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: _Chip(
              palette: palette,
              text: surah == null ? '' : context.l10n.surahTitle(surah.displayName),
              onTap: onSurah,
            ),
          ),
          SizedBox(width: 6.w),
          _Chip(
            palette: palette,
            text: ayah == null ? '' : context.l10n.ayahNumber(AppDigits.of(ayah.number)),
            onTap: onNumber,
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.palette, required this.text, required this.onTap});

  final MushafPalette palette;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(context.corners.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(context.corners.md),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.titleSmall?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(width: 4.w),
              AppIcon(
                HugeIcons.strokeRoundedArrowDown01,
                size: 16.sp,
                color: palette.inkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Preset extends StatelessWidget {
  const _Preset({
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final MushafPalette palette;
  final String label;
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
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          child: Text(
            label,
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
