import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// The accuracy of a test as a ring that fills up when the result opens,
/// with the percentage in its middle.
class MushafTasmeeAccuracyRing extends StatelessWidget {
  const MushafTasmeeAccuracyRing({
    super.key,
    required this.palette,
    required this.accuracy,
  });

  final MushafPalette palette;

  /// 0..1.
  final double accuracy;

  @override
  Widget build(BuildContext context) {
    final size = 128.w;
    final color = accuracy >= 0.8
        ? palette.correct.withValues(alpha: 1)
        : accuracy >= 0.5
        ? palette.accent
        : palette.mistake.withValues(alpha: 1);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: accuracy),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => SizedBox(
        width: size,
        height: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: v,
              strokeWidth: 10.w,
              strokeCap: StrokeCap.round,
              color: color,
              backgroundColor: palette.card,
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${AppDigits.of((v * 100).round())}%',
                    style: context.textStyles.headlineMedium?.copyWith(
                      color: palette.ink,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    context.l10n.qAccuracy,
                    style: context.textStyles.labelMedium?.copyWith(
                      color: palette.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
