import 'dart:math' as math;

import 'package:flutter/rendering.dart';

/// The surah banner, drawn in the manner of the printed Mushaf: a framed
/// band with a double rule, a rosette medallion at each end, and in the
/// middle a cartouche with lobed, pointed ends that holds the surah name.
/// A thin chain of diamonds ties each rosette to the cartouche.
///
/// Drawn rather than an image, so it takes the reading theme's colours and
/// stays sharp at any size.
class MushafBannerPainter extends CustomPainter {
  MushafBannerPainter({
    required this.frame,
    required this.brand,
    required this.accent,
    required this.page,
  });

  /// Rules of the band.
  final Color frame;

  /// Rosettes, the band's tint and the cartouche outline.
  final Color brand;

  /// Gold: rosette stars, inner rule of the cartouche, diamonds.
  final Color accent;

  /// Paper colour, inside the cartouche and the rosettes.
  final Color page;

  /// Fraction of the width the cartouche (with its lobes) spans.
  static const double cartoucheShare = 0.5;

  /// Cartouche whose straight top runs from [x0] to [x1]; its ends swell
  /// into pointed lobes reaching [lobe] beyond.
  Path _cartouche(
    double x0,
    double x1,
    double top,
    double bottom,
    double lobe,
  ) {
    final cy = (top + bottom) / 2;
    final half = (bottom - top) / 2;
    return Path()
      ..moveTo(x0, top)
      ..lineTo(x1, top)
      ..cubicTo(
        x1 + lobe * 0.85,
        top,
        x1 + lobe * 0.98,
        cy - half * 0.4,
        x1 + lobe,
        cy,
      )
      ..cubicTo(
        x1 + lobe * 0.98,
        cy + half * 0.4,
        x1 + lobe * 0.85,
        bottom,
        x1,
        bottom,
      )
      ..lineTo(x0, bottom)
      ..cubicTo(
        x0 - lobe * 0.85,
        bottom,
        x0 - lobe * 0.98,
        cy + half * 0.4,
        x0 - lobe,
        cy,
      )
      ..cubicTo(
        x0 - lobe * 0.98,
        cy - half * 0.4,
        x0 - lobe * 0.85,
        top,
        x0,
        top,
      )
      ..close();
  }

  /// Eight-point star: two squares, one turned by 45°.
  Path _star(Offset c, double radius) {
    final path = Path();
    for (final turn in [0.0, math.pi / 4]) {
      for (var i = 0; i < 4; i++) {
        final a = turn + i * math.pi / 2;
        final p = c + Offset(math.cos(a), math.sin(a)) * radius;
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      path.close();
    }
    return path;
  }

  Path _diamond(Offset c, double rx, double ry) => Path()
    ..moveTo(c.dx, c.dy - ry)
    ..lineTo(c.dx + rx, c.dy)
    ..lineTo(c.dx, c.dy + ry)
    ..lineTo(c.dx - rx, c.dy)
    ..close();

  void _rosette(Canvas canvas, Offset c, double r, double stroke) {
    // Scalloped disc: a ring of small circles round a brand disc.
    final body = Paint()..color = brand;
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * r * 0.8,
        r * 0.24,
        body,
      );
    }
    canvas.drawCircle(c, r * 0.86, body);
    canvas.drawCircle(c, r * 0.66, Paint()..color = page);
    canvas.drawPath(_star(c, r * 0.56), Paint()..color = accent);
    canvas.drawCircle(c, r * 0.2, Paint()..color = brand);
    canvas.drawCircle(c, r * 0.08, Paint()..color = page);
    canvas.drawCircle(
      c,
      r * 0.66,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * 0.6
        ..color = accent,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final w = size.width;
    final cy = h / 2;
    final s = (h * 0.03).clamp(0.8, 3.0);

    // The band.
    final band = RRect.fromRectAndRadius(
      Rect.fromLTWH(s, h * 0.14, w - s * 2, h * 0.72),
      Radius.circular(h * 0.08),
    );
    canvas.drawRRect(
      band,
      Paint()..color = Color.alphaBlend(brand.withValues(alpha: 0.1), page),
    );
    canvas.drawRRect(
      band,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 1.3
        ..color = frame,
    );
    canvas.drawRRect(
      band.deflate(h * 0.07),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.6
        ..color = frame.withValues(alpha: 0.6),
    );

    // The cartouche.
    final lobe = h * 0.42;
    final span = w * cartoucheShare;
    final x0 = (w - span) / 2 + lobe;
    final x1 = (w + span) / 2 - lobe;
    final outer = _cartouche(x0, x1, h * 0.04, h * 0.96, lobe);
    canvas.drawPath(outer, Paint()..color = page);
    canvas.drawPath(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 1.4
        ..color = brand,
    );
    final inset = h * 0.1;
    canvas.drawPath(
      _cartouche(x0, x1, h * 0.04 + inset, h * 0.96 - inset, lobe - inset),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.7
        ..color = accent,
    );

    // A gold point at each tip of the cartouche.
    for (final x in [x0 - lobe, x1 + lobe]) {
      canvas.drawPath(
        _diamond(Offset(x, cy), h * 0.07, h * 0.16),
        Paint()..color = accent,
      );
    }

    // Rosettes at both ends, a little larger than the band.
    final r = h * 0.44;
    final rosetteX = [h * 0.12 + r, w - h * 0.12 - r];
    for (final x in rosetteX) {
      _rosette(canvas, Offset(x, cy), r, s);
    }

    // Between each rosette and the cartouche: a lattice of eight-point
    // stars, outlined, with gold diamonds between them.
    final tile = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.7
      ..color = brand.withValues(alpha: 0.55);
    final gold = Paint()..color = accent;
    final step = h * 0.62;
    final from = [rosetteX[0] + r * 1.1, x1 + lobe + h * 0.1];
    final to = [x0 - lobe - h * 0.1, rosetteX[1] - r * 1.1];
    for (var side = 0; side < 2; side++) {
      final length = to[side] - from[side];
      final count = (length / step).floor();
      if (count < 1) continue;
      // Centred in the gap, a whole number of tiles.
      final start = from[side] + (length - count * step) / 2 + step / 2;
      for (var i = 0; i < count; i++) {
        final x = start + i * step;
        canvas.drawPath(_star(Offset(x, cy), h * 0.2), tile);
        canvas.drawCircle(Offset(x, cy), h * 0.045, gold);
        if (i < count - 1) {
          canvas.drawPath(
            _diamond(Offset(x + step / 2, cy), h * 0.05, h * 0.1),
            gold,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(MushafBannerPainter old) =>
      old.frame != frame ||
      old.brand != brand ||
      old.accent != accent ||
      old.page != page;
}
