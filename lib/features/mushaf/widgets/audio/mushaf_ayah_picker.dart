import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_sheet_search_field.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_surah_list.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Picks a verse the way the index does: the surah list, opened on the
/// verse's surah with its verses unfolded and filterable by number or words.
/// Tapping a surah row takes its first verse, or its last when
/// [surahPicksEnd] (for the end of a range). Returns the verse's uq.
Future<int?> showMushafAyahPicker(
  BuildContext context, {
  required int initialUq,
  required String title,
  bool surahPicksEnd = false,
}) {
  return showMushafModal<int>(
    context,
    builder: (_) => _AyahPicker(
      initialUq: initialUq,
      title: title,
      surahPicksEnd: surahPicksEnd,
    ),
  );
}

class _AyahPicker extends ConsumerStatefulWidget {
  const _AyahPicker({
    required this.initialUq,
    required this.title,
    required this.surahPicksEnd,
  });

  final int initialUq;
  final String title;
  final bool surahPicksEnd;

  @override
  ConsumerState<_AyahPicker> createState() => _AyahPickerState();
}

class _AyahPickerState extends ConsumerState<_AyahPicker> {
  final _query = TextEditingController();
  String _filter = '';

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final initial = MushafEngine.ayah(widget.initialUq);

    return MushafSheet(
      fill: true,
      padded: false,
      title: widget.title,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.insets.md),
            child: MushafSheetSearchField(
              controller: _query,
              palette: palette,
              hint: context.l10n.qSearchASurahByName,
              onChanged: (value) => setState(() => _filter = value),
              onSubmitted: (_) => FocusScope.of(context).unfocus(),
            ),
          ),
          SizedBox(height: context.insets.sm),
          Expanded(
            child: MushafSurahList(
              query: _filter,
              palette: palette,
              currentSurah: initial?.surah ?? 1,
              openCurrent: true,
              onSurah: (surah) {
                final number = widget.surahPicksEnd ? surah.ayahCount : 1;
                Navigator.of(
                  context,
                ).pop(MushafEngine.ayahOf(surah.number, number)?.uq);
              },
              onAyah: (ayah) => Navigator.of(context).pop(ayah.uq),
            ),
          ),
        ],
      ),
    );
  }
}
