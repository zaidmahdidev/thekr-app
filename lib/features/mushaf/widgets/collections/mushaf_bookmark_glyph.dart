import 'package:flutter/material.dart';

/// A ribbon bookmark (rectangle with a V notch at the bottom), filled or
/// outlined, in a collection colour. Drawn by hand so it can be filled: the
/// icon set only has outlines.
class MushafBookmarkGlyph extends StatelessWidget {
  const MushafBookmarkGlyph({
    super.key,
    required this.color,
    required this.size,
    this.filled = true,
    this.child,
  });

  final Color color;

  /// Height of the ribbon; the width is 72% of it.
  final double size;
  final bool filled;

  /// Drawn centred in the upper part of the ribbon (a check, an initial).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 0.72,
      height: size,
      child: CustomPaint(
        painter: _BookmarkPainter(color: color, filled: filled),
        child: child == null
            ? null
            : Align(alignment: const Alignment(0, -0.3), child: child),
      ),
    );
  }
}

class _BookmarkPainter extends CustomPainter {
  _BookmarkPainter({required this.color, required this.filled});

  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = w * 0.18;
    final stroke = filled ? 0.0 : w * 0.11;
    final inset = stroke / 2;
    final path = Path()
      ..moveTo(inset, inset + r)
      ..quadraticBezierTo(inset, inset, inset + r, inset)
      ..lineTo(w - inset - r, inset)
      ..quadraticBezierTo(w - inset, inset, w - inset, inset + r)
      ..lineTo(w - inset, h - inset)
      ..lineTo(w / 2, h * 0.74)
      ..lineTo(inset, h - inset)
      ..close();
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BookmarkPainter old) =>
      old.color != color || old.filled != filled;
}
