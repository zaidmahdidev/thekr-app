import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// A small page in a reading theme: its paper, ink, bar colour and a verse
/// number, so the choice is made by seeing it, not by reading a name.
class MushafThemeCard extends StatelessWidget {
  const MushafThemeCard({
    super.key,
    required this.theme,
    required this.selected,
    required this.onTap,
  });

  final MushafTheme theme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = MushafPalette.of(theme);
    final radius = BorderRadius.circular(context.corners.lg);

    return GestureDetector(
      onTap: () {
        onTap();
      },
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 96.h,
            decoration: BoxDecoration(
              color: p.page,
              borderRadius: radius,
              border: Border.all(
                color: selected ? p.brand : p.frame.withValues(alpha: 0.3),
                width: selected ? 2.5 : 1,
              ),
              boxShadow: selected ? context.shadows.medium : null,
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                children: [
                  Column(
                    children: [
                      Container(height: 12.h, color: p.brand),
                      Expanded(
                        child: Center(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                const TextSpan(text: 'بِسۡمِ ٱللَّهِ '),
                                TextSpan(
                                  text: MushafAssets.ayahNumberGlyphs(1),
                                  style: TextStyle(
                                    fontFamily: MushafAssets.ayahNumberFont,
                                    package: MushafAssets.package,
                                    color: p.brand,
                                  ),
                                ),
                              ],
                            ),
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontFamily: MushafAssets.hafsFont,
                              package: MushafAssets.package,
                              fontSize: 15.sp,
                              color: p.ink,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(bottom: 6.h),
                        child: Container(
                          width: 28.w,
                          height: 2.h,
                          color: p.frame.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                  if (selected)
                    PositionedDirectional(
                      top: 18.h,
                      end: 6.w,
                      child: Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          color: p.brand,
                          shape: BoxShape.circle,
                        ),
                        child: AppIcon(
                          HugeIcons.strokeRoundedTick02,
                          size: 12.sp,
                          color: p.onBrand,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            theme.title,
            style: context.textStyles.labelMedium?.copyWith(
              color: DefaultTextStyle.of(context).style.color,
              fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
