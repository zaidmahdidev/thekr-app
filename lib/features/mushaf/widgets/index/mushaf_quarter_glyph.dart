import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// A small pie showing where a quarter sits in its hizb: a quarter, half or
/// three quarters filled, and a full disc for the start of a hizb, like the
/// marks in a printed Mushaf margin.
class MushafQuarterGlyph extends StatelessWidget {
  const MushafQuarterGlyph({
    super.key,
    required this.quarterInHizb,
    required this.palette,
  });

  /// 0 = start of the hizb, 1 = ¼, 2 = ½, 3 = ¾.
  final int quarterInHizb;
  final MushafPalette palette;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(22.w),
      painter: _QuarterPainter(
        fraction: quarterInHizb == 0 ? 1 : quarterInHizb / 4,
        fill: palette.accent,
        ring: palette.accent.withValues(alpha: 0.45),
      ),
    );
  }
}

class _QuarterPainter extends CustomPainter {
  _QuarterPainter({
    required this.fraction,
    required this.fill,
    required this.ring,
  });

  final double fraction;
  final Color fill;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final stroke = radius * 0.16;
    canvas.drawCircle(
      center,
      radius - stroke / 2,
      Paint()
        ..color = ring
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    final inner = Rect.fromCircle(center: center, radius: radius - stroke * 2);
    canvas.drawArc(
      inner,
      -math.pi / 2,
      2 * math.pi * fraction,
      true,
      Paint()..color = fill,
    );
  }

  @override
  bool shouldRepaint(_QuarterPainter old) =>
      old.fraction != fraction || old.fill != fill || old.ring != ring;
}
