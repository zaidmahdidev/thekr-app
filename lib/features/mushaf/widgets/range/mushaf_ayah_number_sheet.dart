import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_ayah_picker_row.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Picks a verse of [surah] from its verses, one line each (number, opening
/// words, page) like the index, opened on [selected]. Verses outside
/// [min]..[max] are faded and cannot be chosen (the end of a range cannot
/// come before its start). Returns the verse number.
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

  /// Up to this many verses the sheet is as tall as its list.
  static const _short = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final info = MushafEngine.surah(surah);
    final ayahs = MushafEngine.ayahsOfSurah(surah);
    final top = max ?? ayahs.length;
    final extent = MushafAyahPickerRow.extent;
    final short = ayahs.length <= _short;

    return MushafSheet(
      title: title,
      subtitle: info == null ? null : context.l10n.surahTitle(info.displayName),
      fill: !short,
      child: ListView.builder(
        shrinkWrap: short,
        physics: short ? const NeverScrollableScrollPhysics() : null,
        padding: EdgeInsets.symmetric(horizontal: context.insets.sm),
        // Opens with the chosen verse in view.
        controller: ScrollController(
          initialScrollOffset: ((selected - 3) * extent).clamp(
            0,
            double.infinity,
          ),
        ),
        itemExtent: extent,
        itemCount: ayahs.length,
        itemBuilder: (context, i) {
          final ayah = ayahs[i];
          final enabled = ayah.number >= min && ayah.number <= top;
          return Opacity(
            opacity: enabled ? 1 : 0.35,
            child: IgnorePointer(
              ignoring: !enabled,
              child: MushafAyahPickerRow(
                ayah: ayah,
                palette: palette,
                selected: ayah.number == selected,
                onTap: () => Navigator.of(context).pop(ayah.number),
              ),
            ),
          );
        },
      ),
    );
  }
}
