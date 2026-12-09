import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_view_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/list/mushaf_auto_scroll_ticker.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_page.dart';

/// The Mushaf pages one under the other, for auto-scroll in page mode: the
/// pages glide up continuously instead of being turned. Starts on the page
/// the reader is on and keeps it in step.
class MushafVerticalPages extends ConsumerStatefulWidget {
  const MushafVerticalPages({super.key, required this.onSelectionDone});

  final VoidCallback onSelectionDone;

  @override
  ConsumerState<MushafVerticalPages> createState() =>
      _MushafVerticalPagesState();
}

class _MushafVerticalPagesState extends ConsumerState<MushafVerticalPages>
    with SingleTickerProviderStateMixin, MushafAutoScrollTicker {
  ScrollController? _scroll;
  double _extent = 0;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Index, search, bookmarks, khatma: bring the page asked for to the top.
    ref.listen<MushafJumpRequest?>(mushafJumpProvider, (_, request) {
      final scroll = _scroll;
      if (request == null || scroll == null || !scroll.hasClients) return;
      scroll.jumpTo(
        ((request.page - 1) * _extent).clamp(
          0.0,
          scroll.position.maxScrollExtent,
        ),
      );
    });
    return LayoutBuilder(
      builder: (context, constraints) {
        final extent = constraints.maxHeight;
        if (_scroll == null || extent != _extent) {
          final page = ref.read(mushafReaderProvider).page;
          _extent = extent;
          _scroll?.dispose();
          _scroll = ScrollController(initialScrollOffset: (page - 1) * extent);
          initAutoScroll(_scroll!);
        }
        return NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n is ScrollUpdateNotification) {
              final page = (n.metrics.pixels / _extent).round() + 1;
              ref
                  .read(mushafReaderProvider.notifier)
                  .onPageChanged(page.clamp(1, MushafEngine.pageCount));
            }
            if (n is ScrollStartNotification && n.dragDetails != null) {
              ref.read(mushafAutoScrollProvider.notifier).pause();
            }
            return false;
          },
          child: ListView.builder(
            controller: _scroll,
            itemExtent: extent,
            itemCount: MushafEngine.pageCount,
            itemBuilder: (context, i) => MushafPage(
              key: ValueKey('v$i'),
              page: i + 1,
              onSelectionDone: widget.onSelectionDone,
            ),
          ),
        );
      },
    );
  }
}
