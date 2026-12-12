import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Fits a Mushaf page laid out at its base size to the space, filling it:
/// the page is scaled to the width (or the height, if that is shorter), and
/// whatever height is left is shared between its lines, so the page reaches
/// from top to bottom with airy lines and no empty band above or below.
/// The glyphs keep their shape: only the space between lines grows, and by
/// at most [maxSpread] of the page's height.
///
/// The [child] must take the height it is given and share it out (a
/// `Column` with `MainAxisAlignment.spaceBetween`). With [spread] off (the
/// short opening pages) the page is only fitted and centred.
class MushafPageFill extends SingleChildRenderObjectWidget {
  const MushafPageFill({
    super.key,
    required this.spread,
    this.maxSpread = 0.4,
    required super.child,
  });

  final bool spread;
  final double maxSpread;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPageFill(spread: spread, maxSpread: maxSpread);

  @override
  void updateRenderObject(BuildContext context, _RenderPageFill renderObject) {
    renderObject
      ..spread = spread
      ..maxSpread = maxSpread;
  }
}

class _RenderPageFill extends RenderProxyBox {
  _RenderPageFill({required bool spread, required double maxSpread})
    : _spread = spread,
      _maxSpread = maxSpread;

  bool _spread;
  set spread(bool value) {
    if (value == _spread) return;
    _spread = value;
    markNeedsLayout();
  }

  double _maxSpread;
  set maxSpread(double value) {
    if (value == _maxSpread) return;
    _maxSpread = value;
    markNeedsLayout();
  }

  double _scale = 1;
  Offset _offset = Offset.zero;

  @override
  void performLayout() {
    final child = this.child;
    size = constraints.biggest;
    if (child == null || !size.isFinite) {
      size = constraints.smallest;
      return;
    }
    // The page at its base size.
    child.layout(const BoxConstraints(), parentUsesSize: true);
    final base = child.size;
    if (base.isEmpty) return;

    _scale = math.min(size.width / base.width, size.height / base.height);
    var height = base.height;
    if (_spread) {
      // The height left once the page fills the width, shared by its lines.
      height = math.min(size.height / _scale, base.height * (1 + _maxSpread));
      child.layout(
        BoxConstraints.tightFor(width: base.width, height: height),
        parentUsesSize: true,
      );
    }
    _offset = Offset(
      (size.width - base.width * _scale) / 2,
      (size.height - height * _scale) / 2,
    );
  }

  Matrix4 get _transform => Matrix4.identity()
    ..translateByDouble(_offset.dx, _offset.dy, 0, 1)
    ..scaleByDouble(_scale, _scale, 1, 1);

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(child, offset),
      oldLayer: layer as TransformLayer?,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;
  @override
  double computeMaxIntrinsicWidth(double height) => 0;
  @override
  double computeMinIntrinsicHeight(double width) => 0;
  @override
  double computeMaxIntrinsicHeight(double width) => 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;
}
