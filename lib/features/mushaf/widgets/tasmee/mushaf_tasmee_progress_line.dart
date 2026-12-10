import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Thin line along the foot of the tasmee bar: how much of the page was
/// recited (or downloaded). It glides to each new value.
class MushafTasmeeProgressLine extends StatelessWidget {
  const MushafTasmeeProgressLine({
    super.key,
    required this.value,
    required this.color,
  });

  /// 0..1.
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 3.h,
      child: ColoredBox(
        color: color.withValues(alpha: 0.18),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: value.clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          builder: (_, v, _) => FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: v,
            child: ColoredBox(color: color),
          ),
        ),
      ),
    );
  }
}
