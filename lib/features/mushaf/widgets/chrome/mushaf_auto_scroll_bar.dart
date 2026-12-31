import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_view_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Controls shown while auto-scroll is on: pause / resume, the speed slider
/// with its value, and stop. A tap on the text also pauses and resumes.
class MushafAutoScrollBar extends ConsumerWidget {
  const MushafAutoScrollBar({super.key, required this.palette});

  final MushafPalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auto = ref.watch(mushafAutoScrollProvider);
    final notifier = ref.read(mushafAutoScrollProvider.notifier);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.insets.md,
        0,
        context.insets.md,
        context.insets.sm + MediaQuery.paddingOf(context).bottom,
      ),
      child: Material(
        color: palette.brand,
        elevation: 6,
        shadowColor: palette.ink.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(context.corners.xl),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Row(
            children: [
              IconButton(
                tooltip: auto.paused ? context.l10n.commonResume : context.l10n.qPause,
                onPressed: () {
                  notifier.togglePause();
                },
                icon: AppIcon(
                  auto.paused
                      ? HugeIcons.strokeRoundedPlay
                      : HugeIcons.strokeRoundedPause,
                  size: 24.sp,
                  color: palette.onBrand,
                ),
              ),
              AppIcon(
                HugeIcons.strokeRoundedTurtle,
                size: 16.sp,
                color: palette.onBrand.withValues(alpha: 0.7),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: palette.onBrand,
                    inactiveTrackColor: palette.onBrand.withValues(alpha: 0.3),
                    thumbColor: palette.onBrand,
                    overlayColor: palette.onBrand.withValues(alpha: 0.12),
                    trackHeight: 3.h,
                  ),
                  child: Slider(
                    min: 1,
                    max: 10,
                    divisions: 9,
                    value: auto.speed.toDouble(),
                    onChanged: (v) {
                      if (v.round() != auto.speed) {
                        notifier.setSpeed(v.round());
                      }
                    },
                  ),
                ),
              ),
              AppIcon(
                HugeIcons.strokeRoundedRabbit,
                size: 16.sp,
                color: palette.onBrand.withValues(alpha: 0.7),
              ),
              SizedBox(
                width: 28.w,
                child: Text(
                  AppDigits.of(auto.speed),
                  textAlign: TextAlign.center,
                  style: context.textStyles.titleSmall?.copyWith(
                    color: palette.onBrand,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: context.l10n.qStopScrolling,
                onPressed: () {
                  notifier.stop();
                },
                icon: AppIcon(
                  HugeIcons.strokeRoundedCancel01,
                  size: 22.sp,
                  color: palette.onBrand,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
