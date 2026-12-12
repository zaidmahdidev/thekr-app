import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tasmee_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_highlight_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_view_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_basmala.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_line_view.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_page_frame.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_page_number.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_surah_banner.dart';
import 'package:thekr_app/features/mushaf/widgets/surah_info/mushaf_surah_info_sheet.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_zoom_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_flowing_page.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_page_fill.dart';

/// How long a press must last before it selects a verse. A little shorter
/// than the platform default so selecting feels responsive.
const _selectHold = Duration(milliseconds: 380);

/// One Mushaf page: margin header, the 15 lines scaled to the screen, and the
/// page number.
///
/// Touches are handled here for the whole page, so a long press can be
/// dragged across lines to select a range of verses:
/// * tap: shows / hides the bars (or clears a selection);
/// * long press: selects the verse under the finger;
/// * long press + drag: extends the selection to the verse under the finger;
/// * release: [onSelectionDone] (the screen opens the verse sheet).
class MushafPage extends ConsumerStatefulWidget {
  const MushafPage({
    super.key,
    required this.page,
    required this.onSelectionDone,
    this.wholePage = false,
    this.inRun = false,
  });

  /// One of the pages scrolled one under the other: enlarged, the page
  /// takes its full height and the run scrolls (no scroll of its own).
  final bool inRun;

  final int page;
  final VoidCallback onSelectionDone;

  /// Always fit the whole page (one half of a two-page spread), even in
  /// landscape where a single page otherwise fills the width and scrolls.
  final bool wholePage;

  @override
  ConsumerState<MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends ConsumerState<MushafPage> {
  /// Fingers on the page, by pointer, for the pinch.
  final _fingers = <int, Offset>{};
  double? _pinchStart;
  double _scaleAtStart = 1;

  double _spread() {
    final points = _fingers.values.toList();
    return (points[0] - points[1]).distance;
  }

  // A pinch is read from the raw pointers, outside the gesture arena, so
  // it never competes with turning pages, taps or the long press.
  void _onPointerDown(PointerDownEvent e) {
    _fingers[e.pointer] = e.position;
    if (_fingers.length == 2) {
      _pinchStart = _spread();
      _scaleAtStart = ref.read(mushafTextScaleProvider);
      ref.read(mushafZoomedProvider.notifier).state = true;
    }
  }

  void _onPointerMove(PointerMoveEvent e) {
    if (!_fingers.containsKey(e.pointer)) return;
    _fingers[e.pointer] = e.position;
    final start = _pinchStart;
    if (start == null || _fingers.length < 2 || start == 0) return;
    ref
        .read(mushafTextScaleProvider.notifier)
        .live(_scaleAtStart * _spread() / start);
  }

  void _onPointerUp(PointerEvent e) {
    _fingers.remove(e.pointer);
    if (_fingers.length < 2 && _pinchStart != null) {
      _pinchStart = null;
      ref.read(mushafTextScaleProvider.notifier).settle();
      ref.read(mushafZoomedProvider.notifier).state = false;
    }
  }

  MushafPageLayout? _layout;
  final List<(GlobalKey, MushafLine)> _lines = [];

  /// Verse where the current long press started.
  int? _anchor;
  int? _lastExtent;

  @override
  void initState() {
    super.initState();
    _layout = MushafEngine.cachedPage(widget.page);
    if (_layout == null) _load();
  }

  Future<void> _load() async {
    final layout = await MushafEngine.loadPage(widget.page);
    if (mounted) setState(() => _layout = layout);
  }

  // ------------------------------------------------------------- touches

  /// The word under [global], or the nearest word on the nearest line.
  MushafWord? _wordAt(Offset global) {
    MushafWord? best;
    var bestDistance = double.infinity;
    for (final (key, line) in _lines) {
      final box = key.currentContext?.findRenderObject();
      if (box is! RenderParagraph || !box.attached) continue;
      final local = box.globalToLocal(global);
      final dy = local.dy < 0
          ? -local.dy
          : (local.dy > box.size.height ? local.dy - box.size.height : 0.0);
      if (dy > bestDistance) continue;
      final position = box.getPositionForOffset(
        Offset(local.dx.clamp(0, box.size.width), box.size.height / 2),
      );
      final word = MushafLineView.wordAt(line, position.offset);
      if (word != null) {
        best = word;
        bestDistance = dy;
      }
    }
    return best;
  }

  void _onTap() {
    if (ref.read(mushafAutoScrollProvider).active) {
      ref.read(mushafAutoScrollProvider.notifier).togglePause();
      return;
    }
    final highlights = ref.read(mushafHighlightProvider.notifier);
    if (ref.read(mushafHighlightProvider).selected.isNotEmpty) {
      highlights.clearSelection();
      return;
    }
    ref.read(mushafReaderProvider.notifier).toggleChrome();
  }

  void _onLongPressStart(LongPressStartDetails details) {
    final word = _wordAt(details.globalPosition);
    if (word == null) return;
    _anchor = word.ayahUq;
    _lastExtent = word.ayahUq;
    ref.read(mushafHighlightProvider.notifier).select(word.ayahUq);
    ref.read(mushafReaderProvider.notifier).setChrome(false);
  }

  void _onLongPressMove(LongPressMoveUpdateDetails details) {
    final anchor = _anchor;
    if (anchor == null) return;
    final word = _wordAt(details.globalPosition);
    if (word == null || word.ayahUq == _lastExtent) return;
    _lastExtent = word.ayahUq;
    ref.read(mushafHighlightProvider.notifier).selectRange(anchor, word.ayahUq);
  }

  void _onLongPressEnd(LongPressEndDetails details) {
    if (_anchor == null) return;
    _anchor = null;
    _lastExtent = null;
    widget.onSelectionDone();
  }

  // --------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final tajweed = ref.watch(mushafSettingsProvider.select((s) => s.tajweed));
    final testing = ref.watch(mushafTasmeeProvider.select((t) => t.active));
    // A word waiting for correction shows a card above the tasmee bar.
    final correcting = ref.watch(
      mushafTasmeeSessionProvider.select((t) => t.status.correction != null),
    );
    final layout = _layout;

    final landscape =
        !widget.wholePage &&
        MediaQuery.orientationOf(context) == Orientation.landscape;

    final body = layout == null
        ? _Loading(palette: palette)
        : RawGestureDetector(
            behavior: HitTestBehavior.opaque,
            gestures: {
              TapGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                    TapGestureRecognizer.new,
                    (r) => r.onTap = _onTap,
                  ),
              LongPressGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                    LongPressGestureRecognizer
                  >(
                    () => LongPressGestureRecognizer(duration: _selectHold),
                    (r) => r
                      ..onLongPressStart = _onLongPressStart
                      ..onLongPressMoveUpdate = _onLongPressMove
                      ..onLongPressEnd = _onLongPressEnd,
                  ),
            },
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: context.insets.sm),
              child: _PageBody(
                layout: layout,
                palette: palette,
                fontFamily: MushafEngine.fontFamily(
                  widget.page,
                  dark: palette.isDark,
                  tajweed: tajweed,
                ),
                lines: _lines,
                // Landscape: the page fills the width and scrolls down, so
                // the text keeps a comfortable size instead of shrinking to
                // fit the short screen.
                fit: landscape ? BoxFit.fitWidth : BoxFit.contain,
                onSurahTap: (s) => showMushafSurahInfo(context, s),
              ),
            ),
          );

    final reserve = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      // Room for the tasmee bar, so it never covers a line. The recitation
      // player needs none: it shows only with the bars, above them, and
      // hides with them, so the page keeps its full size.
      height: testing ? (correcting ? 250.h : 110.h) : 0,
    );

    // Pinched past the page's own size: the words flow onto more lines.
    final scale = ref.watch(mushafTextScaleProvider);
    final flowing = layout != null && scale > 1.05;

    final Widget? flowingColumn = !flowing
        ? null
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MushafPageHeader(page: widget.page, palette: palette),
              SizedBox(height: context.insets.sm),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.insets.md),
                child: MushafFlowingPage(
                  layout: layout,
                  palette: palette,
                  fontFamily: MushafEngine.fontFamily(
                    widget.page,
                    dark: palette.isDark,
                    tajweed: tajweed,
                  ),
                  scale: scale,
                  onTap: _onTap,
                  onLongPressAyah: (uq) {
                    ref.read(mushafHighlightProvider.notifier).select(uq);
                    widget.onSelectionDone();
                  },
                  onSurahTap: (s) => showMushafSurahInfo(context, s),
                ),
              ),
              SizedBox(height: context.insets.sm),
              MushafPageNumber(page: widget.page, palette: palette),
              reserve,
            ],
          );

    // Landscape: the page fills the width, so it is taller than the screen.
    final Widget landscapeColumn = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MushafPageHeader(page: widget.page, palette: palette),
        SizedBox(height: context.insets.sm),
        body,
        SizedBox(height: context.insets.sm),
        MushafPageNumber(page: widget.page, palette: palette),
        reserve,
      ],
    );

    final Widget content = flowing
        ? widget.inRun
              ? flowingColumn!
              : SingleChildScrollView(child: flowingColumn)
        : landscape
        ? widget.inRun
              ? landscapeColumn
              : SingleChildScrollView(child: landscapeColumn)
        : Column(
            children: [
              MushafPageHeader(page: widget.page, palette: palette),
              Expanded(child: body),
              MushafPageNumber(page: widget.page, palette: palette),
              // Room for the recitation player, so it never covers a
              // line.
              reserve,
            ],
          );

    return Listener(
      onPointerDown: _onPointerDown,
      onPointerMove: _onPointerMove,
      onPointerUp: _onPointerUp,
      onPointerCancel: _onPointerUp,
      child: ColoredBox(
        color: palette.page,
        // In a run of pages only the run keeps clear of the system bars;
        // a page there would add the gap again above each page.
        child: SafeArea(
          top: !widget.inRun,
          bottom: !widget.inRun,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: context.insets.sm),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// The page's blocks laid out at the base size and fitted to the space, so
/// every line is scaled by the same factor.
class _PageBody extends StatelessWidget {
  const _PageBody({
    required this.layout,
    required this.palette,
    required this.fontFamily,
    required this.lines,
    required this.fit,
    required this.onSurahTap,
  });

  /// How the page is fitted to the space (whole page, or full width).
  final BoxFit fit;

  /// Tap on a surah banner.
  final ValueChanged<int> onSurahTap;

  final MushafPageLayout layout;
  final MushafPalette palette;
  final String fontFamily;

  /// Filled with each line and the key of its text, for hit testing.
  final List<(GlobalKey, MushafLine)> lines;

  @override
  Widget build(BuildContext context) {
    // Keys are kept across rebuilds (same line, same key) so highlight-only
    // rebuilds do not recreate the paragraphs.
    final previous = List.of(lines);
    lines.clear();
    var lineIndex = 0;

    final children = <Widget>[];
    for (final block in layout.blocks) {
      switch (block) {
        case MushafSurahHeader():
          children.add(
            MushafSurahBanner(
              surah: block.surah,
              palette: palette,
              onTap: () => onSurahTap(block.surah),
            ),
          );
        case MushafBasmala():
          children.add(MushafBasmalaLine(surah: block.surah, palette: palette));
        case MushafLine():
          final key = lineIndex < previous.length
              ? previous[lineIndex].$1
              : GlobalKey();
          lineIndex++;
          lines.add((key, block));
          children.add(
            MushafLineView(
              line: block,
              fontFamily: fontFamily,
              palette: palette,
              paragraphKey: key,
              page: layout.page,
            ),
          );
      }
    }

    final page = IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        // Given more height than it needs, the page shares it between its
        // lines (see MushafPageFill).
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: children,
      ),
    );

    return RepaintBoundary(
      child: fit == BoxFit.contain
          // The page fills the screen top to bottom; the two short opening
          // pages stay centred.
          ? MushafPageFill(spread: layout.page > 2, child: page)
          : FittedBox(fit: fit, child: page),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({required this.palette});

  final MushafPalette palette;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox.square(
        dimension: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: palette.frame.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}
