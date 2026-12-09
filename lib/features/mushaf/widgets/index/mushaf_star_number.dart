import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/quran_text.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// The eight-point star ornament of the Mushaf, shipped with the Quran
/// package (an asset path, so the library itself is never imported).
const String kMushafStarOrnament =
    'packages/quran_library/assets/svg/suraNum.svg';

/// A surah or juz number inside the Mushaf star ornament.
class MushafStarNumber extends StatelessWidget {
  const MushafStarNumber({
    super.key,
    required this.number,
    required this.palette,
    this.filled = false,
  });

  final int number;
  final MushafPalette palette;

  /// Solid star for the current item, so it reads at a glance.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final size = 42.w;
    // A solid star with a white number; the current item's star is gold so
    // it stands out in the list.
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SvgPicture.asset(
            kMushafStarOrnament,
            width: size,
            height: size,
            colorFilter: ColorFilter.mode(
              filled ? palette.accent : palette.brand,
              BlendMode.srcIn,
            ),
          ),
          Text(
            QuranText.digits(number),
            style: context.textStyles.labelMedium?.copyWith(
              color: palette.onBrand,
              fontWeight: FontWeight.w700,
              fontSize: number > 99 ? 10.sp : 12.sp,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}
