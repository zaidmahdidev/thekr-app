import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/quran_text.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_search_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_quarter_glyph.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_page_frame.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// A hizb quarter inside a juz: its mark, name ("ربع الحزب ٣"), the opening
/// words of its first verse and its page.
class MushafQuarterRow extends StatelessWidget {
  const MushafQuarterRow({
    super.key,
    required this.start,
    required this.palette,
    required this.current,
    required this.onTap,
  });

  /// First verse of the quarter.
  final MushafAyah start;
  final MushafPalette palette;
  final bool current;
  final VoidCallback onTap;

  static double get extent => 58.h;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.md);
    return SizedBox(
      height: extent,
      child: Material(
        color: current
            ? palette.accent.withValues(alpha: 0.16)
            : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.insets.sm),
            child: Row(
              children: [
                MushafQuarterGlyph(
                  quarterInHizb: start.quarterInHizb,
                  palette: palette,
                ),
                SizedBox(width: context.insets.sm + 2.w),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mushafQuarterName(start.quarter),
                        maxLines: 1,
                        style: context.textStyles.labelMedium?.copyWith(
                          color: current ? palette.brand : palette.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        MushafSearchText.firstWords(start.text, 7),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: MushafAssets.hafsFont,
                          package: MushafAssets.package,
                          fontSize: 15.sp,
                          height: 1.45,
                          color: palette.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: context.insets.sm),
                Text(
                  context.l10n.pageShort(QuranText.digits(start.page)),
                  style: context.textStyles.labelSmall?.copyWith(
                    color: palette.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
