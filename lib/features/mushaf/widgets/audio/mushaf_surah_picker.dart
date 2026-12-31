import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_star_number.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Picks a surah from the list (opens on [initial]). Returns its number.
Future<int?> showMushafSurahPicker(
  BuildContext context, {
  required String title,
  required int initial,
}) {
  return showMushafModal<int>(
    context,
    builder: (_) => _SurahPicker(title: title, initial: initial),
  );
}

class _SurahPicker extends ConsumerWidget {
  const _SurahPicker({required this.title, required this.initial});

  final String title;
  final int initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final surahs = MushafEngine.surahs();
    final rowHeight = 60.h;

    return MushafSheet(
      fill: true,
      padded: false,
      title: title,
      child: ListView.builder(
        // Opens with the current choice in view.
        controller: ScrollController(
          initialScrollOffset: ((initial - 3) * rowHeight).clamp(
            0,
            double.infinity,
          ),
        ),
        itemExtent: rowHeight,
        itemCount: surahs.length,
        itemBuilder: (context, i) {
          final s = surahs[i];
          final selected = s.number == initial;
          return InkWell(
            onTap: () => Navigator.of(context).pop(s.number),
            child: Container(
              color: selected ? palette.brand.withValues(alpha: 0.1) : null,
              padding: EdgeInsets.symmetric(horizontal: context.insets.md),
              child: Row(
                children: [
                  MushafStarNumber(
                    number: s.number,
                    palette: palette,
                    filled: selected,
                  ),
                  SizedBox(width: context.insets.sm),
                  Expanded(
                    child: Text(
                      context.l10n.surahTitle(s.displayName),
                      style: context.textStyles.titleSmall?.copyWith(
                        color: palette.ink,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    context.l10n.ayahCount(s.ayahCount),
                    style: context.textStyles.labelSmall?.copyWith(
                      color: palette.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
