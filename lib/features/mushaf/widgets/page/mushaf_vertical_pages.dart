import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_view_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_zoom_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/list/mushaf_auto_scroll_ticker.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_page.dart';

/// The Mushaf pages one under the other (the vertical page flow, and
/// auto-scroll): one continuous scroll. At the page's own size each page is
/// a screen tall; with the text enlarged, or in landscape (the page fills
/// the width, so it is taller than the screen), each page is as tall as it
/// needs and the run around it is the only scroll, anchored on the page it
/// opened on (heights differ, so positions are not computed but laid out).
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
  bool? _flowingWas;

  /// Enlarged text: the page the run is anchored on.
  final Key _center = UniqueKey();
  late int _anchor = ref.read(mushafReaderProvider).page;

  /// Enlarged text: the pages built, to tell which one is at the top.
  final Map<int, BuildContext> _built = {};

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  void _fresh(ScrollController controller) {
    _scroll?.dispose();
    _scroll = controller;
    initAutoScroll(controller);
  }

  void _onPage(int page) => ref
      .read(mushafReaderProvider.notifier)
      .onPageChanged(page.clamp(1, MushafEngine.pageCount));

  /// Enlarged text: the page whose top is nearest above the screen's top.
  void _track() {
    int? best;
    var bestTop = -double.infinity;
    final limit = MediaQuery.paddingOf(context).top + 8;
    _built.forEach((page, ctx) {
      final box = ctx.findRenderObject();
      if (box is! RenderBox || !box.attached) return;
      final top = box.localToGlobal(Offset.zero).dy;
      if (top <= limit && top > bestTop) {
        bestTop = top;
        best = page;
      }
    });
    if (best != null) _onPage(best!);
  }

  Widget _page(int page, {required bool inRun}) => _Tracked(
    page: page,
    registry: _built,
    child: MushafPage(
      key: ValueKey('v$page'),
      page: page,
      inRun: inRun,
      onSelectionDone: widget.onSelectionDone,
    ),
  );

  @override
  Widget build(BuildContext context) {
    // Pages at their natural height: the text enlarged, or landscape.
    final flowing =
        ref.watch(mushafTextScaleProvider) > 1.05 ||
        MediaQuery.orientationOf(context) == Orientation.landscape;

    // Index, search, bookmarks, khatma: bring the page asked for to the top.
    ref.listen<MushafJumpRequest?>(mushafJumpProvider, (_, request) {
      final scroll = _scroll;
      if (request == null || scroll == null || !scroll.hasClients) return;
      // The reader (and the page slider, the header) learn the page at once:
      // a jump is not a drag, so the run's own tracking may not report it.
      _onPage(request.page);
      if (flowing) {
        setState(() {
          _anchor = request.page;
          _built.clear();
        });
        scroll.jumpTo(0);
        return;
      }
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
        final page = ref.read(mushafReaderProvider).page;
        if (_scroll == null || extent != _extent || flowing != _flowingWas) {
          _extent = extent;
          _flowingWas = flowing;
          _anchor = page;
          _built.clear();
          _fresh(
            ScrollController(
              initialScrollOffset: flowing ? 0 : (page - 1) * extent,
            ),
          );
        }

        final Widget list = flowing
            ? CustomScrollView(
                controller: _scroll,
                center: _center,
                slivers: [
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => _page(_anchor - 1 - i, inRun: true),
                      childCount: _anchor - 1,
                    ),
                  ),
                  SliverList(
                    key: _center,
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => _page(_anchor + i, inRun: true),
                      childCount: MushafEngine.pageCount - _anchor + 1,
                    ),
                  ),
                ],
              )
            : ListView.builder(
                controller: _scroll,
                itemExtent: extent,
                itemCount: MushafEngine.pageCount,
                itemBuilder: (context, i) => MushafPage(
                  key: ValueKey('v${i + 1}'),
                  page: i + 1,
                  onSelectionDone: widget.onSelectionDone,
                ),
              );

        return NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.depth != 0) return false;
            if (n is ScrollUpdateNotification) {
              if (flowing) {
                _track();
              } else {
                _onPage((n.metrics.pixels / _extent).round() + 1);
              }
            }
            if (n is ScrollStartNotification && n.dragDetails != null) {
              ref.read(mushafAutoScrollProvider.notifier).pause();
            }
            return false;
          },
          child: list,
        );
      },
    );
  }
}

/// Registers a built page with the run while it is laid out.
class _Tracked extends StatefulWidget {
  const _Tracked({
    required this.page,
    required this.registry,
    required this.child,
  });

  final int page;
  final Map<int, BuildContext> registry;
  final Widget child;

  @override
  State<_Tracked> createState() => _TrackedState();
}

class _TrackedState extends State<_Tracked> {
  @override
  void initState() {
    super.initState();
    widget.registry[widget.page] = context;
  }

  @override
  void dispose() {
    if (identical(widget.registry[widget.page], context)) {
      widget.registry.remove(widget.page);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
