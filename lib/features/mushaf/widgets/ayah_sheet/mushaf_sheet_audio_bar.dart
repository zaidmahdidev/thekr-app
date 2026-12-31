import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_audio_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Listening, at the foot of the verse sheet: the reciter (tap to change),
/// then the three ways to listen from here: this verse, on to the end of
/// the Quran, or a passage from here (to the end of the surah, to adjust).
class MushafSheetAudioBar extends ConsumerWidget {
  const MushafSheetAudioBar({
    super.key,
    required this.palette,
    required this.isRange,
    required this.onPlay,
    required this.onContinue,
    required this.onPassage,
    required this.onReciter,
  });

  final MushafPalette palette;

  /// Several verses are selected: «play» plays them, no «continue».
  final bool isRange;
  final VoidCallback onPlay;
  final VoidCallback onContinue;
  final VoidCallback onPassage;
  final VoidCallback onReciter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reciter = ref.watch(mushafAudioProvider.select((s) => s.reciter));

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: InkWell(
            onTap: onReciter,
            borderRadius: BorderRadius.circular(context.corners.md),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIcon(
                    HugeIcons.strokeRoundedHeadphones,
                    size: 16.sp,
                    color: palette.brand,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    reciter.displayName,
                    style: context.textStyles.labelMedium?.copyWith(
                      color: palette.inkMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  AppIcon(
                    HugeIcons.strokeRoundedArrowDown01,
                    size: 14.sp,
                    color: palette.inkMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 6.h),
        Row(
          children: [
            Expanded(
              child: _Choice(
                palette: palette,
                icon: HugeIcons.strokeRoundedPlay,
                label: isRange ? context.l10n.qVerses : context.l10n.qVerse,
                primary: true,
                onTap: onPlay,
              ),
            ),
            if (!isRange) ...[
              SizedBox(width: context.insets.sm),
              Expanded(
                child: _Choice(
                  palette: palette,
                  icon: HugeIcons.strokeRoundedPlayCircle,
                  label: context.l10n.qContinue,
                  onTap: onContinue,
                ),
              ),
            ],
            SizedBox(width: context.insets.sm),
            Expanded(
              child: _Choice(
                palette: palette,
                icon: HugeIcons.strokeRoundedRepeat,
                label: context.l10n.qFromTo,
                onTap: onPassage,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.palette,
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  final MushafPalette palette;
  final AppIconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final fg = primary ? palette.onBrand : palette.brand;
    final radius = BorderRadius.circular(context.corners.lg);
    return Material(
      color: primary ? palette.brand : palette.brand.withValues(alpha: 0.1),
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: SizedBox(
          height: 44.h,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(icon, size: 18.sp, color: fg),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.labelLarge?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
