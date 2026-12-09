import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_index_providers.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_juz_tile.dart';

/// The 30 juz with their hizb quarters. The current juz opens unfolded and
/// scrolled into view, with the current quarter highlighted.
class MushafJuzList extends ConsumerStatefulWidget {
  const MushafJuzList({
    super.key,
    required this.palette,
    required this.onJuz,
    required this.onQuarter,
  });

  final MushafPalette palette;

  /// Called with the juz number when its row is tapped.
  final ValueChanged<int> onJuz;
  final ValueChanged<MushafAyah> onQuarter;

  @override
  ConsumerState<MushafJuzList> createState() => _MushafJuzListState();
}

class _MushafJuzListState extends ConsumerState<MushafJuzList> {
  ScrollController? _controller;
  late final Set<int> _expanded = {ref.read(mushafIndexPositionProvider).juz};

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

  /// Puts the current (open) juz near the top with a hint of the previous
  /// one above it; exact because only that juz is open at this point.
  double _initialOffset(
    double viewport,
    EdgeInsets padding,
    int current,
    int openQuarters,
  ) {
    final extent = MushafJuzTile.extent;
    final total =
        padding.vertical +
        MushafEngine.juzCount * extent +
        MushafJuzTile.expandedExtra(openQuarters);
    final target = padding.top + (current - 1) * extent - extent * 0.5;
    final max = total - viewport;
    return target.clamp(0.0, max < 0 ? 0.0 : max);
  }

  void _toggle(int juz) {
    setState(() {
      if (!_expanded.remove(juz)) _expanded.add(juz);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final position = ref.watch(mushafIndexPositionProvider);
    final groups = ref.watch(mushafJuzQuartersProvider);
    final padding = _padding(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final controller = _controller ??= ScrollController(
          initialScrollOffset: _initialOffset(
            constraints.maxHeight,
            padding,
            position.juz,
            groups[position.juz - 1].length,
          ),
        );
        return Scrollbar(
          controller: controller,
          child: ListView.builder(
            controller: controller,
            padding: padding,
            itemCount: MushafEngine.juzCount,
            itemBuilder: (context, i) {
              final juz = i + 1;
              return MushafJuzTile(
                key: ValueKey(juz),
                juz: juz,
                quarters: groups[i],
                palette: palette,
                current: juz == position.juz,
                currentQuarter: position.quarter,
                expanded: _expanded.contains(juz),
                onTap: () => widget.onJuz(juz),
                onToggle: () => _toggle(juz),
                onQuarter: widget.onQuarter,
              );
            },
          ),
        );
      },
    );
  }
}
