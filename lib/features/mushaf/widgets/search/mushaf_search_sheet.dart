import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_search_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_sheet_empty_state.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_sheet_search_field.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_sheet_shell.dart';
import 'package:thekr_app/features/mushaf/widgets/search/mushaf_recent_searches.dart';
import 'package:thekr_app/features/mushaf/widgets/search/mushaf_search_jump_card.dart';
import 'package:thekr_app/features/mushaf/widgets/search/mushaf_search_result_card.dart';
import 'package:thekr_app/features/mushaf/widgets/search/mushaf_search_stats.dart';
import 'package:thekr_app/features/mushaf/widgets/search/mushaf_search_surah_chips.dart';
import 'package:thekr_app/features/mushaf/widgets/search/mushaf_search_whole_word_toggle.dart';

/// Opens the Quran search of the reader, focused and ready to type.
Future<void> showMushafSearch(BuildContext context) {
  return showMushafSheet<void>(
    context,
    builder: (_) => const MushafSearchSheet(),
  );
}

/// The search sheet: field, «بحث مطابق», live counts, then a direct verse
/// jump, matching surahs and the verse results; recent searches while the
/// field is empty.
class MushafSearchSheet extends ConsumerStatefulWidget {
  const MushafSearchSheet({super.key});

  @override
  ConsumerState<MushafSearchSheet> createState() => _MushafSearchSheetState();
}

class _MushafSearchSheetState extends ConsumerState<MushafSearchSheet> {
  static const _anim = Duration(milliseconds: 200);

  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String value) =>
      ref.read(mushafSearchProvider.notifier).setQuery(value);

  void _remember() =>
      ref.read(mushafRecentSearchesProvider.notifier).add(_controller.text);

  void _useRecent(String query) {
    _controller.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    _onChanged(query);
  }

  void _setWholeWord(bool value) {
    ref.read(mushafSearchProvider.notifier).setWholeWord(value);
  }

  /// Remembers the query, moves the reader behind the sheet, then closes.
  void _goToAyah(int uq) {
    _remember();
    mushafGoToAyah(ref, uq);
    Navigator.of(context).pop();
  }

  void _goToSurah(MushafSurah surah) {
    final first = MushafEngine.ayahOf(surah.number, 1);
    if (first != null) {
      _goToAyah(first.uq);
      return;
    }
    _remember();
    mushafGoToPage(ref, surah.startPage);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final state = ref.watch(mushafSearchProvider);
    final outcome = state.outcome;
    final showStats =
        !state.isEmpty && outcome != null && outcome.hits.isNotEmpty;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.insets.md),
          child: MushafSheetSearchField(
            controller: _controller,
            focusNode: _focus,
            autofocus: true,
            palette: palette,
            hint: 'ابحث عن آية أو سورة',
            onChanged: _onChanged,
            onSubmitted: (_) => _remember(),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            context.insets.md,
            4.h,
            context.insets.md,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: _anim,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: AlignmentDirectional.centerStart,
                    children: [...previous, ?current],
                  ),
                  child: showStats
                      ? MushafSearchStats(
                          key: ValueKey(
                            '${outcome.query}|${outcome.wholeWord}',
                          ),
                          outcome: outcome,
                          palette: palette,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              MushafSearchWholeWordToggle(
                value: state.wholeWord,
                palette: palette,
                onChanged: _setWholeWord,
              ),
            ],
          ),
        ),
        AnimatedOpacity(
          opacity: state.searching ? 1 : 0,
          duration: _anim,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.insets.md),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(context.corners.rc360),
              child: LinearProgressIndicator(
                minHeight: 2.h,
                color: palette.brand,
                backgroundColor: palette.brand.withValues(alpha: 0.1),
              ),
            ),
          ),
        ),
        SizedBox(height: 4.h),
        Expanded(
          child: AnimatedSwitcher(
            duration: _anim,
            child: state.isEmpty
                ? _idle(context, palette)
                : _results(context, palette, state),
          ),
        ),
      ],
    );
  }

  /// Before typing: recent searches, or a short guide to what works.
  Widget _idle(BuildContext context, MushafPalette palette) {
    final recent = ref.watch(mushafRecentSearchesProvider);
    if (recent.isEmpty) {
      return MushafSheetEmptyState(
        key: const ValueKey('guide'),
        icon: HugeIcons.strokeRoundedSearch01,
        palette: palette,
        title: 'ابحث في القرآن الكريم',
        message:
            'اكتب كلمة من آية أو اسم سورة، ولا حاجة للتشكيل أو الهمزات.\n'
            'وللانتقال مباشرة اكتب «٢:٢٥٥» أو «البقرة ٢٥٥».',
      );
    }
    final notifier = ref.read(mushafRecentSearchesProvider.notifier);
    return ListView(
      key: const ValueKey('recent'),
      padding: EdgeInsets.fromLTRB(
        context.insets.md,
        context.insets.sm,
        context.insets.md,
        context.insets.md + MediaQuery.paddingOf(context).bottom,
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        MushafRecentSearches(
          items: recent,
          palette: palette,
          onSelect: _useRecent,
          onRemove: notifier.remove,
          onClear: () {
            notifier.clear();
          },
        ),
      ],
    );
  }

  Widget _results(
    BuildContext context,
    MushafPalette palette,
    MushafSearchState state,
  ) {
    final outcome = state.outcome;
    final hits = outcome?.hits ?? const <MushafSearchHit>[];
    final settled = !state.searching && outcome != null;
    final nothing =
        settled && hits.isEmpty && state.jump == null && state.surahs.isEmpty;
    final side = context.insets.md;

    return CustomScrollView(
      key: const ValueKey('results'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: context.insets.sm)),
        if (state.jump != null)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 0, side, context.insets.sm),
            sliver: SliverToBoxAdapter(
              child: MushafSearchJumpCard(
                ayah: state.jump!,
                palette: palette,
                onTap: () => _goToAyah(state.jump!.uq),
              ),
            ),
          ),
        if (state.surahs.isNotEmpty)
          SliverPadding(
            padding: EdgeInsets.only(bottom: context.insets.sm),
            sliver: SliverToBoxAdapter(
              child: MushafSearchSurahChips(
                surahs: state.surahs,
                palette: palette,
                onSelect: _goToSurah,
              ),
            ),
          ),
        if (state.tooShort && state.jump == null && state.surahs.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: MushafSheetEmptyState(
              icon: HugeIcons.strokeRoundedTextFont,
              palette: palette,
              title: 'أكمل الكتابة',
              message: 'اكتب حرفين على الأقل للبحث في الآيات.',
            ),
          ),
        if (nothing)
          SliverFillRemaining(
            hasScrollBody: false,
            child: MushafSheetEmptyState(
              icon: HugeIcons.strokeRoundedSearchRemove,
              palette: palette,
              title: 'لا نتائج لـ «${state.query.trim()}»',
              message: state.wholeWord
                  ? 'البحث المطابق يطلب الكلمة كاملة. جرّب إيقافه للعثور على '
                        'الكلمة داخل كلمات أخرى.'
                  : 'تأكد من الكلمة، أو جرّب جزءاً منها.',
              action: state.wholeWord
                  ? FilledButton.tonal(
                      onPressed: () => _setWholeWord(false),
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.brand.withValues(alpha: 0.12),
                        foregroundColor: palette.brand,
                      ),
                      child: const Text('إيقاف البحث المطابق'),
                    )
                  : null,
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: side),
          sliver: SliverList.builder(
            itemCount: hits.length,
            itemBuilder: (context, i) {
              final hit = hits[i];
              return MushafSearchResultCard(
                key: ValueKey(hit.uq),
                hit: hit,
                palette: palette,
                onTap: () => _goToAyah(hit.uq),
              );
            },
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: context.insets.md + MediaQuery.paddingOf(context).bottom,
          ),
        ),
      ],
    );
  }
}
