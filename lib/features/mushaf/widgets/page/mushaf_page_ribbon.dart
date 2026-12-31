import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/widgets/toast_utils.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_collections_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// The ribbon in the page's margin: one tap puts «آخر قراءة» on this page
/// (its first verse, the same mark the verse sheet sets), a second tap on
/// the same page takes it off. Filled when the mark is on this page.
class MushafPageRibbon extends ConsumerWidget {
  const MushafPageRibbon({
    super.key,
    required this.page,
    required this.palette,
  });

  final int page;
  final MushafPalette palette;

  static const _id = MushafCollectionsNotifier.lastReadId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mark = ref
        .watch(mushafCollectionsProvider)
        .where((c) => c.id == _id)
        .firstOrNull
        ?.entries
        .firstOrNull
        ?.ayahUq;
    final here = mark != null && MushafEngine.ayah(mark)?.page == page;

    void toggle() {
      final notifier = ref.read(mushafCollectionsProvider.notifier);
      if (here) {
        notifier.toggle(_id, [mark]);
        showToast(text: context.l10n.qTheLastReadMarkWas);
        return;
      }
      final first = MushafEngine.firstAyahOfPage(page);
      if (first == null) return;
      notifier.toggle(_id, [first.uq]);
      showToast(text: context.l10n.qTheLastReadMarkWas2);
    }

    return Semantics(
      button: true,
      selected: here,
      label: here ? context.l10n.qRemoveTheLastReadMark : context.l10n.qPlaceTheLastReadMark,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: toggle,
        child: SizedBox(
          width: 36.w,
          height: 30.h,
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: here ? 1 : 0),
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              builder: (context, t, _) => Transform.scale(
                scale: 1 + 0.12 * t * (1 - t) * 4,
                child: CustomPaint(
                  size: Size(15.w, 21.w),
                  painter: _RibbonPainter(
                    fill: Color.lerp(
                      palette.frame.withValues(alpha: 0),
                      palette.brand,
                      t.clamp(0, 1),
                    )!,
                    edge: Color.lerp(
                      palette.frame.withValues(alpha: 0.55),
                      palette.brand,
                      t.clamp(0, 1),
                    )!,
                    accent: palette.accent.withValues(alpha: t.clamp(0, 1)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A bookmark ribbon: a band with a swallow-tail notch, a fine gold line
/// across its top when filled.
class _RibbonPainter extends CustomPainter {
  _RibbonPainter({
    required this.fill,
    required this.edge,
    required this.accent,
  });

  final Color fill;
  final Color edge;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = w * 0.18;
    final path = Path()
      ..moveTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, h)
      ..lineTo(w / 2, h * 0.74)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.1
        ..strokeJoin = StrokeJoin.round
        ..color = edge,
    );
    canvas.drawLine(
      Offset(w * 0.22, h * 0.2),
      Offset(w * 0.78, h * 0.2),
      Paint()
        ..strokeWidth = w * 0.08
        ..strokeCap = StrokeCap.round
        ..color = accent,
    );
  }

  @override
  bool shouldRepaint(_RibbonPainter old) =>
      old.fill != fill || old.edge != edge || old.accent != accent;
}
