import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_collection.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_bookmark_glyph.dart';

/// The five collection colours as bookmarks; the chosen one grows, fills
/// and shows a check.
class MushafCollectionColorPicker extends StatelessWidget {
  const MushafCollectionColorPicker({
    super.key,
    required this.value,
    required this.palette,
    required this.onChanged,
  });

  final int value;
  final MushafPalette palette;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final c in MushafCollectionColors.all)
          _choice(c, c.color.toARGB32() == value),
      ],
    );
  }

  Widget _choice(MushafCollectionColor c, bool selected) {
    return Semantics(
      button: true,
      selected: selected,
      label: c.name,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (selected) return;
          onChanged(c.color.toARGB32());
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
          child: AnimatedScale(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            scale: selected ? 1.18 : 0.92,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: selected ? 1 : 0.75,
              child: MushafBookmarkGlyph(
                color: c.color,
                size: 34.w,
                filled: true,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, a) =>
                      ScaleTransition(scale: a, child: child),
                  child: selected
                      ? AppIcon(
                          HugeIcons.strokeRoundedTick02,
                          key: const ValueKey('check'),
                          size: 16.sp,
                          color: palette.onBrand,
                          strokeWidth: 2.4,
                        )
                      : const SizedBox.shrink(key: ValueKey('none')),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
