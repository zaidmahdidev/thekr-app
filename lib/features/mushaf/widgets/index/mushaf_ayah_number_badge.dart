import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/quran_text.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// Verse number in a small tinted ring (verse pickers, search results).
class MushafAyahNumberBadge extends StatelessWidget {
  const MushafAyahNumberBadge({
    super.key,
    required this.number,
    required this.palette,
  });

  final int number;
  final MushafPalette palette;

  @override
  Widget build(BuildContext context) {
    final size = 30.w;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.brand.withValues(alpha: 0.1),
        shape: BoxShape.circle,
        border: Border.all(
          color: palette.brand.withValues(alpha: 0.45),
          width: 1,
        ),
      ),
      child: Text(
        QuranText.digits(number),
        style: context.textStyles.labelSmall?.copyWith(
          color: palette.brand,
          fontWeight: FontWeight.w700,
          fontSize: number > 99 ? 9.sp : 11.sp,
          height: 1,
        ),
      ),
    );
  }
}
