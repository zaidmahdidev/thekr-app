import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';

/// Picks a verse number in [surah] from a grid of its numbers, opened on
/// [selected]. Numbers outside [min]..[max] are shown faded and cannot be
/// chosen (the end of a range cannot come before its start). Returns the
/// number.
Future<int?> showMushafAyahNumberSheet(
  BuildContext context, {
  required String title,
  required int surah,
  required int selected,
  int min = 1,
  int? max,
}) {
  return showMushafModal<int>(
    context,
    builder: (_) => _AyahNumberSheet(
      title: title,
      surah: surah,
      selected: selected,
      min: min,
      max: max,
    ),
  );
}

class _AyahNumberSheet extends ConsumerWidget {
  const _AyahNumberSheet({
    required this.title,
    required this.surah,
    required this.selected,
    required this.min,
    required this.max,
  });

  final String title;
  final int surah;
  final int selected;
  final int min;
  final int? max;

  static const _columns = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final info = MushafEngine.surah(surah);
    final count = info?.ayahCount ?? 0;
    final top = max ?? count;
    final cell = 46.h;
    final gap = 6.w;
    // Opens with the chosen number in view.
    final row = (selected - 1) ~/ _columns;

    return MushafSheet(
      title: title,
      subtitle: info == null ? null : 'سورة ${info.plainName}',
      fill: count > 60,
      // A short surah: the grid sits in the sheet; a long one scrolls.
      child: GridView.builder(
        shrinkWrap: count <= 60,
        physics: count <= 60 ? const NeverScrollableScrollPhysics() : null,
        controller: ScrollController(
          initialScrollOffset: ((row - 2) * (cell + gap)).clamp(
            0,
            double.infinity,
          ),
        ),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _columns,
          mainAxisExtent: cell,
          mainAxisSpacing: gap,
          crossAxisSpacing: gap,
        ),
        itemCount: count,
        itemBuilder: (context, i) {
          final n = i + 1;
          final enabled = n >= min && n <= top;
          final chosen = n == selected;
          return Material(
            color: chosen ? palette.brand : palette.card,
            borderRadius: BorderRadius.circular(context.corners.md),
            child: InkWell(
              borderRadius: BorderRadius.circular(context.corners.md),
              onTap: enabled ? () => Navigator.of(context).pop(n) : null,
              child: Center(
                child: Text(
                  AppDigits.of(n),
                  style: context.textStyles.titleSmall?.copyWith(
                    color: chosen
                        ? palette.onBrand
                        : enabled
                        ? palette.ink
                        : palette.inkMuted.withValues(alpha: 0.35),
                    fontWeight: chosen ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
