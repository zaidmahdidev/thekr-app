import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_highlight_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_view_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/list/mushaf_auto_scroll_ticker.dart';
import 'package:thekr_app/features/mushaf/widgets/list/mushaf_list_verse.dart';

/// Total number of verses.
const int _totalAyahs = 6236;

/// The Quran verse by verse, one continuous scroll across surahs.
///
/// It is built around an anchor verse: verses after it grow downward and
/// verses before it upward, so it opens exactly on any verse without
/// measuring the ones above. Jumping (index, search, recitation) moves the
/// anchor. While scrolling it keeps the reader's page in step, so switching
/// back to the Mushaf opens where the reader stopped.
class MushafListView extends ConsumerStatefulWidget {
  const MushafListView({
    super.key,
    required this.onTap,
    required this.onOpenAyah,
  });

  final VoidCallback onTap;
  final ValueChanged<int> onOpenAyah;

  @override
  ConsumerState<MushafListView> createState() => _MushafListViewState();
}

class _MushafListViewState extends ConsumerState<MushafListView>
    with SingleTickerProviderStateMixin, MushafAutoScrollTicker {
  final ScrollController _scroll = ScrollController();
  final Key _center = UniqueKey();
  late int _anchor;

  /// Built verses, to find the one at the top of the screen.
  final Map<int, BuildContext> _built = {};

  /// Verse at the top of the screen.
  int? _top;

  @override
  void initState() {
    super.initState();
    _anchor = _startAyah();
    initAutoScroll(_scroll);
  }

  /// The verse last worked with if it is on the current page, otherwise the
  /// first verse of the page.
  int _startAyah() {
    final page = ref.read(mushafReaderProvider).page;
    final last = MushafReaderNotifier.lastAyah;
    final lastAyah = last == null ? null : MushafEngine.ayah(last);
    if (lastAyah != null && lastAyah.page == page) return lastAyah.uq;
    return MushafEngine.firstAyahOfPage(page)?.uq ?? 1;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _jumpTo(int uq) {
    setState(() {
      _anchor = uq.clamp(1, _totalAyahs);
      _built.clear();
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// Keeps the verse being recited in view, as the Mushaf pages do: a verse
  /// already laid out (the next one, almost always) is scrolled to gently;
  /// only a far one is jumped to.
  void _follow(int uq) {
    final ctx = _built[uq];
    final box = ctx?.findRenderObject();
    if (box is RenderBox && box.attached) {
      final top = box.localToGlobal(Offset.zero).dy;
      final height = MediaQuery.sizeOf(context).height;
      // Its start is on screen, in the upper part: nothing to do.
      if (top >= MediaQuery.paddingOf(context).top && top < height * 0.7) {
        return;
      }
      Scrollable.ensureVisible(
        ctx!,
        alignment: 0.08,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
      return;
    }
    _jumpTo(uq);
  }

  bool _isVisible(int uq) {
    final ctx = _built[uq];
    final box = ctx?.findRenderObject();
    if (box is! RenderBox || !box.attached) return false;
    final top = box.localToGlobal(Offset.zero).dy;
    final height = MediaQuery.sizeOf(context).height;
    return top > 0 && top + box.size.height < height;
  }

  /// Finds the verse at the top of the screen and updates the reader's page.
  void _track() {
    final topInset = MediaQuery.paddingOf(context).top + 8;
    int? best;
    var bestTop = double.infinity;
    _built.forEach((uq, ctx) {
      final box = ctx.findRenderObject();
      if (box is! RenderBox || !box.attached) return;
      final top = box.localToGlobal(Offset.zero).dy;
      final bottom = top + box.size.height;
      if (bottom > topInset && top < bestTop) {
        bestTop = top;
        best = uq;
      }
    });
    final found = best;
    if (found == null || found == _top) return;
    _top = found;
    final ayah = MushafEngine.ayah(found);
    if (ayah != null) {
      ref.read(mushafReaderProvider.notifier).onPageChanged(ayah.page);
    }
  }

  void _onTap() {
    final auto = ref.read(mushafAutoScrollProvider);
    if (auto.active) {
      ref.read(mushafAutoScrollProvider.notifier).togglePause();
    } else {
      widget.onTap();
    }
  }

  Widget _verse(int uq) {
    final ayah = MushafEngine.ayah(uq);
    if (ayah == null) return const SizedBox.shrink();
    return _Tracked(
      uq: uq,
      registry: _built,
      child: MushafListVerse(
        key: ValueKey(uq),
        ayah: ayah,
        palette: ref.watch(mushafPaletteProvider),
        onTap: _onTap,
        onOpen: () => widget.onOpenAyah(uq),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);

    // Index, search, bookmarks: go to the verse.
    ref.listen<MushafJumpRequest?>(mushafJumpProvider, (_, request) {
      if (request == null) return;
      final uq =
          request.ayahUq ?? MushafEngine.firstAyahOfPage(request.page)?.uq;
      if (uq != null && !_isVisible(uq)) _jumpTo(uq);
      // The reader (and the page slider, the header) learn the page at once:
      // a jump rebuilds the list without a scroll to report it.
      ref.read(mushafReaderProvider.notifier).onPageChanged(request.page);
    });
    // Recitation: keep the verse being recited on screen.
    ref.listen<int?>(mushafHighlightProvider.select((h) => h.playing), (_, uq) {
      if (uq != null) _follow(uq);
    });

    return ColoredBox(
      color: palette.page,
      child: SafeArea(
        bottom: false,
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n is ScrollUpdateNotification || n is ScrollEndNotification) {
              _track();
            }
            // A drag by the user pauses auto-scroll, so it does not fight
            // the finger.
            if (n is ScrollStartNotification && n.dragDetails != null) {
              ref.read(mushafAutoScrollProvider.notifier).pause();
            }
            return false;
          },
          child: CustomScrollView(
            controller: _scroll,
            center: _center,
            // A screen laid out ahead, so the next verse to recite is
            // usually there to be scrolled to.
            scrollCacheExtent: ScrollCacheExtent.pixels(
              MediaQuery.sizeOf(context).height,
            ),
            slivers: [
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => _verse(_anchor - 1 - i),
                  childCount: _anchor - 1,
                ),
              ),
              SliverList(
                key: _center,
                delegate: SliverChildBuilderDelegate(
                  (context, i) => _verse(_anchor + i),
                  childCount: _totalAyahs - _anchor + 1,
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(height: 120.h + context.insets.lg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Registers a built verse with the list while it is on screen.
class _Tracked extends StatefulWidget {
  const _Tracked({
    required this.uq,
    required this.registry,
    required this.child,
  });

  final int uq;
  final Map<int, BuildContext> registry;
  final Widget child;

  @override
  State<_Tracked> createState() => _TrackedState();
}

class _TrackedState extends State<_Tracked> {
  @override
  void initState() {
    super.initState();
    widget.registry[widget.uq] = context;
  }

  @override
  void dispose() {
    if (identical(widget.registry[widget.uq], context)) {
      widget.registry.remove(widget.uq);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
