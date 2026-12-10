import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/quran_text.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// The page number in its ornament, at the foot of the page.
///
/// As in a printed Mushaf it sits on the outer edge of the page: odd pages
/// are right-hand pages (page 1 is on the right) so their number is on the
/// right, even pages on the left. A thin rule runs from the ornament toward
/// the spine.
class MushafPageNumber extends StatelessWidget {
  const MushafPageNumber({
    super.key,
    required this.page,
    required this.palette,
  });

  final int page;
  final MushafPalette palette;

  bool get _isRightHandPage => page.isOdd;

  @override
  Widget build(BuildContext context) {
    final ornament = CustomPaint(
      painter: _CartouchePainter(
        stroke: palette.frame,
        fill: palette.frame.withValues(alpha: palette.isDark ? 0.14 : 0.08),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 3.h),
        child: Text(
          QuranText.digits(page),
          style: context.textStyles.labelLarge?.copyWith(
            color: palette.frame,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
      ),
    );

    final rule = Expanded(
      child: CustomPaint(
        size: Size.fromHeight(10.h),
        painter: _RulePainter(
          color: palette.frame.withValues(alpha: 0.45),
          // The rule thins out toward the spine.
          fadeToRight: !_isRightHandPage,
        ),
      ),
    );

    // The row is laid out left to right so "right" and "left" mean the
    // physical sides of the page, whatever the app's text direction.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.insets.md),
        child: Row(
          children: _isRightHandPage
              ? [rule, SizedBox(width: 6.w), ornament]
              : [ornament, SizedBox(width: 6.w), rule],
        ),
      ),
    );
  }
}

/// An elongated hexagon with a small diamond at each point.
class _CartouchePainter extends CustomPainter {
  _CartouchePainter({required this.stroke, required this.fill});

  final Color stroke;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final w = size.width;
    final tip = h * 0.55;

    final body = Path()
      ..moveTo(tip, 0)
      ..lineTo(w - tip, 0)
      ..lineTo(w, h / 2)
      ..lineTo(w - tip, h)
      ..lineTo(tip, h)
      ..lineTo(0, h / 2)
      ..close();

    canvas.drawPath(body, Paint()..color = fill);
    canvas.drawPath(
      body,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Inner hairline, for the engraved look.
    final inset = h * 0.16;
    final inner = Path()
      ..moveTo(tip + inset * 0.6, inset)
      ..lineTo(w - tip - inset * 0.6, inset)
      ..lineTo(w - inset, h / 2)
      ..lineTo(w - tip - inset * 0.6, h - inset)
      ..lineTo(tip + inset * 0.6, h - inset)
      ..lineTo(inset, h / 2)
      ..close();
    canvas.drawPath(
      inner,
      Paint()
        ..color = stroke.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6,
    );

    // A small diamond on each point.
    final d = h * 0.16;
    final dot = Paint()..color = stroke;
    for (final cx in [-d * 1.6, w + d * 1.6]) {
      canvas.drawPath(
        Path()
          ..moveTo(cx, h / 2 - d)
          ..lineTo(cx + d, h / 2)
          ..lineTo(cx, h / 2 + d)
          ..lineTo(cx - d, h / 2)
          ..close(),
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(_CartouchePainter old) =>
      old.stroke != stroke || old.fill != fill;
}

/// A hairline that fades out toward one end.
class _RulePainter extends CustomPainter {
  _RulePainter({required this.color, required this.fadeToRight});

  final Color color;
  final bool fadeToRight;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final colors = fadeToRight
        ? [color, color.withValues(alpha: 0)]
        : [color.withValues(alpha: 0), color];
    canvas.drawLine(
      Offset(0, y),
      Offset(size.width, y),
      Paint()
        ..strokeWidth = 1
        ..shader = LinearGradient(
          colors: colors,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
  }

  @override
  bool shouldRepaint(_RulePainter old) =>
      old.color != color || old.fadeToRight != fadeToRight;
}
