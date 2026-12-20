import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_mistake.dart';
import 'package:thekr_app/features/mushaf/widgets/mistakes/mushaf_pencil.dart';

/// A run of characters of a line to paint behind, in one colour.
@immutable
class MushafHighlightRun {
  final int start;
  final int end;
  final Color color;

  /// A small dot above the run instead of a background (marks a verse that
  /// has a note).
  final bool dot;

  /// A teacher's pencil mark drawn over the run (a word with a mistake)
  /// instead of a background.
  final MushafMistake? pencil;

  const MushafHighlightRun(
    this.start,
    this.end,
    this.color, {
    this.dot = false,
    this.pencil,
  });

  @override
  bool operator ==(Object other) =>
      other is MushafHighlightRun &&
      other.start == start &&
      other.end == end &&
      other.color == color &&
      other.dot == dot &&
      other.pencil?.kind == pencil?.kind &&
      other.pencil?.count == pencil?.count;

  @override
  int get hashCode =>
      Object.hash(start, end, color, dot, pencil?.kind, pencil?.count);
}

/// Paints rounded highlights behind the characters of its [RichText] child.
///
/// Runs are painted in list order, so later runs sit on top (the caller puts
/// bookmarks first and the user's selection last).
class MushafHighlightParagraph extends SingleChildRenderObjectWidget {
  const MushafHighlightParagraph({
    super.key,
    required this.runs,
    required RichText super.child,
  });

  final List<MushafHighlightRun> runs;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHighlightParagraph(runs);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHighlightParagraph renderObject,
  ) {
    renderObject.runs = runs;
  }
}

class _RenderHighlightParagraph extends RenderProxyBox {
  _RenderHighlightParagraph(this._runs);

  List<MushafHighlightRun> _runs;

  set runs(List<MushafHighlightRun> value) {
    if (listEquals(value, _runs)) return;
    _runs = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final paragraph = child;
    if (paragraph is RenderParagraph && _runs.isNotEmpty) {
      final canvas = context.canvas;
      final paint = Paint()..style = PaintingStyle.fill;
      // Backgrounds first (pencil marks are drawn after the text).
      for (final run in _runs) {
        if (run.pencil != null) continue;
        final boxes = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: run.start, extentOffset: run.end),
        );
        if (boxes.isEmpty) continue;
        // One rounded rect per run: the line is a single row of text.
        var rect = boxes.first.toRect();
        for (final b in boxes.skip(1)) {
          rect = rect.expandToInclude(b.toRect());
        }
        paint.color = run.color;
        if (run.dot) {
          // Sits just above the verse number, inside the line's own height.
          canvas.drawCircle(
            Offset(
              rect.center.dx,
              rect.top + rect.height * 0.16,
            ).translate(offset.dx, offset.dy),
            rect.height * 0.07,
            paint,
          );
          continue;
        }
        final inset = rect.height * 0.12;
        rect = Rect.fromLTRB(
          rect.left - inset * 0.5,
          rect.top + inset,
          rect.right + inset * 0.5,
          rect.bottom - inset,
        );
        paint.color = run.color;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect.shift(offset),
            Radius.circular(rect.height * 0.3),
          ),
          paint,
        );
      }
    }
    super.paint(context, offset);
    // Pencil marks go over the letters, as on paper.
    if (paragraph is RenderParagraph) {
      for (final run in _runs) {
        final mistake = run.pencil;
        if (mistake == null) continue;
        final boxes = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: run.start, extentOffset: run.end),
        );
        if (boxes.isEmpty) continue;
        var rect = boxes.first.toRect();
        for (final b in boxes.skip(1)) {
          rect = rect.expandToInclude(b.toRect());
        }
        // The line box is taller than the letters: keep to their band.
        final inset = rect.height * 0.12;
        MushafPencil.paint(
          context.canvas,
          Rect.fromLTRB(
            rect.left,
            rect.top + inset,
            rect.right,
            rect.bottom - inset,
          ).shift(offset),
          shape: mistake.kind.shape,
          count: mistake.count,
          color: run.color,
          seed: MushafPencil.seedOf(mistake),
        );
      }
    }
  }
}
