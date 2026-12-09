import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// Segmented control of the index with a pill that slides between tabs.
class MushafIndexTabs extends StatelessWidget {
  const MushafIndexTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.palette,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final MushafPalette palette;
  final ValueChanged<int> onChanged;

  static const _duration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.lg);
    final count = labels.length;
    final x = count < 2 ? 0.0 : -1 + 2 * selected / (count - 1);

    return Container(
      height: 42.h,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(color: palette.card, borderRadius: radius),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: _duration,
            curve: Curves.easeOutCubic,
            // Directional so the first tab sits on the right in RTL.
            alignment: AlignmentDirectional(x, 0),
            child: FractionallySizedBox(
              widthFactor: 1 / count,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.brand,
                  borderRadius: BorderRadius.circular(context.corners.lg - 3.w),
                  boxShadow: context.shadows.low,
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < count; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == selected,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (i != selected) onChanged(i);
                      },
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: _duration,
                          style:
                              (context.textStyles.labelLarge ??
                                      const TextStyle())
                                  .copyWith(
                                    color: i == selected
                                        ? palette.onBrand
                                        : palette.ink,
                                    fontWeight: i == selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                          child: Text(labels[i]),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
