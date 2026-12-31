import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// A small floating bar over the tafsir: listen to the verse, and move
/// verse by verse (or tap the verse to go anywhere).
class MushafTafsirNavBar extends StatelessWidget {
  const MushafTafsirNavBar({
    super.key,
    required this.palette,
    required this.label,
    required this.canNext,
    required this.canPrevious,
    required this.onNext,
    required this.onPrevious,
    required this.onLabel,
    required this.playing,
    required this.onListen,
  });

  final MushafPalette palette;
  final String label;
  final bool canNext;
  final bool canPrevious;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onLabel;

  /// This verse is being recited now.
  final bool playing;
  final VoidCallback onListen;

  /// Room the bar takes over the page, so the text can end above it.
  static double get clearance => 96.h;

  @override
  Widget build(BuildContext context) {
    Widget step(AppIconData icon, String tip, VoidCallback? onTap) {
      return IconButton(
        tooltip: tip,
        onPressed: onTap,
        icon: AppIcon(
          icon,
          size: 22.sp,
          color: onTap == null
              ? palette.inkMuted.withValues(alpha: 0.35)
              : palette.ink,
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(6.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.xl * 2),
        border: Border.all(color: palette.frame.withValues(alpha: 0.12)),
        boxShadow: context.shadows.medium,
      ),
      child: Row(
        children: [
          // RTL: the previous verse is on the right, the next on the left.
          // The icons mirror in RTL, so "left" reads as pointing right.
          step(
            HugeIcons.strokeRoundedArrowLeft01,
            context.l10n.qPreviousVerse,
            canPrevious ? onPrevious : null,
          ),
          Expanded(
            child: InkWell(
              onTap: onLabel,
              borderRadius: BorderRadius.circular(context.corners.xl),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.labelLarge?.copyWith(
                          color: palette.ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    AppIcon(
                      HugeIcons.strokeRoundedArrowDown01,
                      size: 16.sp,
                      color: palette.inkMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
          step(
            HugeIcons.strokeRoundedArrowRight01,
            context.l10n.qNextVerse,
            canNext ? onNext : null,
          ),
          SizedBox(width: 4.w),
          Tooltip(
            message: playing ? context.l10n.qPause : context.l10n.qListenToTheVerse,
            child: Material(
              color: palette.brand,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onListen,
                child: SizedBox.square(
                  dimension: 46.r,
                  child: Center(
                    child: AppIcon(
                      playing
                          ? HugeIcons.strokeRoundedPause
                          : HugeIcons.strokeRoundedHeadphones,
                      size: 22.sp,
                      color: palette.onBrand,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
