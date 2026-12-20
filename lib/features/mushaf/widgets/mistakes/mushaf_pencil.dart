import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_mistake.dart';

/// Draws a teacher's pencil mark on a word: a line under it or a ring
/// around it, slightly uneven like a hand's stroke, with a small tally mark
/// above it for each time beyond the first (up to three). The wobble comes
/// from [seed] (the word), so a mark looks the same every time it is drawn.
class MushafPencil {
  MushafPencil._();

  /// The same wobble for a word on every run of the app.
  static int seedOf(MushafMistake m) => m.ayahUq * 1000 + m.word;

  static void paint(
    Canvas canvas,
    Rect word, {
    required MushafPencilShape shape,
    required int count,
    required Color color,
    required int seed,
  }) {
    final h = word.height;
    final random = math.Random(seed);
    double jitter(double amount) => (random.nextDouble() - 0.5) * 2 * amount;

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color
      ..strokeWidth = h * 0.045;

    switch (shape) {
      case MushafPencilShape.underline:
        // Two light passes, as a pencil goes back over its line.
        final y = word.bottom - h * 0.2;
        for (var pass = 0; pass < 2; pass++) {
          final path = Path();
          final left = word.left - h * 0.06 + jitter(h * 0.04);
          final right = word.right + h * 0.06 + jitter(h * 0.04);
          final steps = math.max(3, ((right - left) / (h * 0.35)).round());
          for (var i = 0; i <= steps; i++) {
            final x = left + (right - left) * i / steps;
            final dy = y + jitter(h * 0.025) + pass * h * 0.03;
            i == 0 ? path.moveTo(x, dy) : path.lineTo(x, dy);
          }
          canvas.drawPath(
            path,
            stroke..color = color.withValues(alpha: color.a * (1 - pass * 0.4)),
          );
        }
        stroke.color = color;
      case MushafPencilShape.ring:
        // An ellipse a little bigger than the word, closed with an overlap
        // where the hand started.
        final ring = Rect.fromCenter(
          center: word.center.translate(0, h * 0.04),
          width: word.width + h * 0.32,
          height: h * 0.78,
        );
        final path = Path();
        final start = -math.pi / 2 + jitter(0.4);
        const sweep = math.pi * 2 + 0.35;
        const steps = 28;
        for (var i = 0; i <= steps; i++) {
          final t = start + sweep * i / steps;
          final wobble = 1 + jitter(0.03);
          final p = Offset(
            ring.center.dx + math.cos(t) * ring.width / 2 * wobble,
            ring.center.dy + math.sin(t) * ring.height / 2 * wobble,
          );
          i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path, stroke);
    }

    // A tally mark above the word's end for each time beyond the first.
    final ticks = (count - 1).clamp(0, 3);
    final tick = stroke..strokeWidth = h * 0.04;
    for (var i = 0; i < ticks; i++) {
      final x = word.left + h * (0.08 + i * 0.12);
      final top = word.top + h * 0.06 + jitter(h * 0.02);
      canvas.drawLine(
        Offset(x + h * 0.03, top),
        Offset(x - h * 0.02, top + h * 0.16),
        tick,
      );
    }
  }
}

/// A word drawn with its pencil mark on top (the verse list, the verse
/// sheet, the enlarged page). With no [mistake] the child is left as is.
class MushafPencilMark extends StatelessWidget {
  const MushafPencilMark({
    super.key,
    required this.mistake,
    required this.color,
    required this.child,
  });

  final MushafMistake? mistake;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final m = mistake;
    if (m == null) return child;
    return CustomPaint(
      foregroundPainter: _PencilPainter(m, color),
      child: child,
    );
  }
}

class _PencilPainter extends CustomPainter {
  _PencilPainter(this.mistake, this.color);

  final MushafMistake mistake;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // The word's line box is taller than its letters: the mark keeps to
    // the middle band, as on the page.
    final rect = Offset.zero & size;
    MushafPencil.paint(
      canvas,
      Rect.fromLTRB(
        rect.left,
        rect.top + rect.height * 0.12,
        rect.right,
        rect.bottom - rect.height * 0.12,
      ),
      shape: mistake.kind.shape,
      count: mistake.count,
      color: color,
      seed: MushafPencil.seedOf(mistake),
    );
  }

  @override
  bool shouldRepaint(_PencilPainter old) =>
      old.mistake.kind != mistake.kind ||
      old.mistake.count != mistake.count ||
      old.color != color;
}
