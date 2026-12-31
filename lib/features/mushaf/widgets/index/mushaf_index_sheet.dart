import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_index_providers.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_index_tabs.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_juz_list.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_sheet_search_field.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_sheet_shell.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_surah_list.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Opens the index («الفهرس») of the reader: surahs and juz, opening on
/// where the reader is.
Future<void> showMushafIndex(BuildContext context) {
  return showMushafSheet<void>(
    context,
    builder: (_) => const MushafIndexSheet(),
  );
}

/// The index sheet: «السور | الأجزاء» tabs, a surah filter, and the lists.
/// Both lists stay mounted so switching tabs keeps their scroll and what is
/// unfolded.
class MushafIndexSheet extends ConsumerStatefulWidget {
  const MushafIndexSheet({super.key});

  @override
  ConsumerState<MushafIndexSheet> createState() => _MushafIndexSheetState();
}

class _MushafIndexSheetState extends ConsumerState<MushafIndexSheet> {
  static const _fade = Duration(milliseconds: 200);

  final _query = TextEditingController();
  String _filter = '';
  int _tab = 0;

  /// The juz list (30 juz and their 240 quarters) is built the first time
  /// its tab is opened, not with the sheet, so the index opens at once.
  bool _juzBuilt = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _setTab(int tab) {
    FocusScope.of(context).unfocus();
    setState(() {
      _tab = tab;
      if (tab == 1) _juzBuilt = true;
    });
  }

  /// Jumps the reader behind the sheet, then closes it, so the page is
  /// already there as the sheet slides away.
  void _goToAyah(MushafAyah ayah) {
    mushafGoToAyah(ref, ayah.uq);
    Navigator.of(context).pop();
  }

  void _goToSurah(MushafSurah surah) {
    final first = MushafEngine.ayahOf(surah.number, 1);
    if (first != null) {
      _goToAyah(first);
      return;
    }
    mushafGoToPage(ref, surah.startPage);
    Navigator.of(context).pop();
  }

  void _goToJuz(int juz) {
    final quarters = ref.read(mushafJuzQuartersProvider)[juz - 1];
    if (quarters.isNotEmpty) {
      _goToAyah(quarters.first);
      return;
    }
    mushafGoToPage(ref, MushafEngine.startPageOfJuz(juz));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.insets.md),
          child: MushafIndexTabs(
            labels: [context.l10n.qSurahs, context.l10n.qJuz],
            selected: _tab,
            palette: palette,
            onChanged: _setTab,
          ),
        ),
        AnimatedSize(
          duration: _fade,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: _tab == 0
              ? Padding(
                  padding: EdgeInsets.fromLTRB(
                    context.insets.md,
                    context.insets.sm + 4.h,
                    context.insets.md,
                    0,
                  ),
                  child: MushafSheetSearchField(
                    controller: _query,
                    palette: palette,
                    hint: context.l10n.qSearchASurahByName,
                    onChanged: (value) => setState(() => _filter = value),
                    onSubmitted: (_) => FocusScope.of(context).unfocus(),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
        SizedBox(height: context.insets.sm),
        Expanded(
          child: Stack(
            children: [
              _layer(
                visible: _tab == 0,
                child: MushafSurahList(
                  query: _filter,
                  palette: palette,
                  onSurah: _goToSurah,
                  onAyah: _goToAyah,
                ),
              ),
              if (_juzBuilt)
                _layer(
                  visible: _tab == 1,
                  child: MushafJuzList(
                    palette: palette,
                    onJuz: _goToJuz,
                    onQuarter: _goToAyah,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// One tab's list: cross-faded, and out of the way of touches and
  /// animations while hidden.
  Widget _layer({required bool visible, required Widget child}) {
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: _fade,
          curve: Curves.easeOut,
          child: TickerMode(
            enabled: visible,
            child: ExcludeSemantics(excluding: !visible, child: child),
          ),
        ),
      ),
    );
  }
}
