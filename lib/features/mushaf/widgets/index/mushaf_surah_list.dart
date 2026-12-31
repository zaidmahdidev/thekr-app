import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_search_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_index_providers.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_sheet_empty_state.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_surah_tile.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// The 114 surahs, filtered by [query], opening centred on the current one.
class MushafSurahList extends ConsumerStatefulWidget {
  const MushafSurahList({
    super.key,
    required this.query,
    required this.palette,
    required this.onSurah,
    required this.onAyah,
    this.currentSurah,
    this.openCurrent = false,
  });

  final String query;
  final MushafPalette palette;
  final ValueChanged<MushafSurah> onSurah;
  final ValueChanged<MushafAyah> onAyah;

  /// Surah to centre and mark; the reader's surah when null.
  final int? currentSurah;

  /// Open with the current surah's verses already unfolded.
  final bool openCurrent;

  @override
  ConsumerState<MushafSurahList> createState() => _MushafSurahListState();
}

class _MushafSurahListState extends ConsumerState<MushafSurahList> {
  ScrollController? _controller;
  late List<MushafSurah> _surahs;
  int? _expanded;

  @override
  void initState() {
    super.initState();
    _surahs = MushafSearchText.filterSurahs(widget.query);
    if (widget.openCurrent) _expanded = widget.currentSurah;
  }

  int _current() =>
      widget.currentSurah ?? ref.read(mushafIndexPositionProvider).surah;

  @override
  void didUpdateWidget(MushafSurahList old) {
    super.didUpdateWidget(old);
    if (old.query == widget.query) return;
    _surahs = MushafSearchText.filterSurahs(widget.query);
    if (_expanded != null && _surahs.every((s) => s.number != _expanded)) {
      _expanded = null;
    }
    // After the new rows are laid out: filtered results start at the top,
    // and clearing the filter comes back to the current surah.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = _controller;
      if (!mounted || controller == null || !controller.hasClients) return;
      final position = controller.position;
      final target = widget.query.trim().isEmpty && _expanded == null
          ? _initialOffset(
              position.viewportDimension,
              _padding(context),
              _current(),
            )
          : 0.0;
      controller.jumpTo(target.clamp(0.0, position.maxScrollExtent));
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  EdgeInsets _padding(BuildContext context) => EdgeInsets.fromLTRB(
    context.insets.md,
    context.insets.sm,
    context.insets.md,
    context.insets.md + MediaQuery.paddingOf(context).bottom,
  );

  /// Offset that centres the current surah; rows have a fixed closed height
  /// and nothing is open yet, so this is exact without a post-frame jump.
  double _initialOffset(double viewport, EdgeInsets padding, int current) {
    final index = _surahs.indexWhere((s) => s.number == current);
    if (index < 0) return 0;
    final extent = MushafSurahTile.extent;
    final total = padding.vertical + _surahs.length * extent;
    final target = padding.top + index * extent - (viewport - extent) / 2;
    final max = total - viewport;
    return target.clamp(0.0, max < 0 ? 0.0 : max);
  }

  void _toggle(MushafSurah surah) {
    setState(() => _expanded = _expanded == surah.number ? null : surah.number);
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final reader = ref.watch(
      mushafIndexPositionProvider.select((p) => p.surah),
    );
    final current = widget.currentSurah ?? reader;

    if (_surahs.isEmpty) {
      return MushafSheetEmptyState(
        icon: HugeIcons.strokeRoundedSearchRemove,
        palette: palette,
        title: widget.query.trim().isEmpty
            ? context.l10n.qLoadingTheIndex
            : context.l10n.qNoSurahWithThisName,
        message: widget.query.trim().isEmpty
            ? null
            : context.l10n.qTryPartOfTheName,
      );
    }

    final padding = _padding(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final controller = _controller ??= ScrollController(
          initialScrollOffset: _initialOffset(
            constraints.maxHeight,
            padding,
            current,
          ),
        );
        return Scrollbar(
          controller: controller,
          child: ListView.builder(
            controller: controller,
            padding: padding,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: _surahs.length,
            itemBuilder: (context, i) {
              final surah = _surahs[i];
              return MushafSurahTile(
                key: ValueKey(surah.number),
                surah: surah,
                palette: palette,
                current: surah.number == current,
                expanded: surah.number == _expanded,
                onTap: () => widget.onSurah(surah),
                onToggleAyahs: () => _toggle(surah),
                onAyah: widget.onAyah,
              );
            },
          ),
        );
      },
    );
  }
}
