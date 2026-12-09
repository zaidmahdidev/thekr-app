import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_tasmee_models.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_copy.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_mode_chip.dart';

/// The text of the tasmee bar: what is going on (it cross-fades as the
/// state changes) and, under it, the mode chip with the progress counts.
class MushafTasmeeStatusText extends StatelessWidget {
  const MushafTasmeeStatusText({
    super.key,
    required this.palette,
    required this.copy,
    required this.mode,
    required this.onMode,
    this.onTap,
  });

  final MushafPalette palette;
  final MushafTasmeeCopy copy;
  final MushafTasmeeMode mode;

  /// Opens the mode picker (null while the mode cannot change).
  final VoidCallback? onMode;

  /// Opens the result (when there is one).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final title = Row(
      key: ValueKey(copy.title),
      children: [
        if (copy.alert) ...[
          AppIcon(
            HugeIcons.strokeRoundedAlertCircle,
            size: 16.sp,
            color: palette.onBrand,
          ),
          SizedBox(width: 4.w),
        ],
        Flexible(
          child: Text(
            copy.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.labelLarge?.copyWith(
              color: palette.onBrand,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.corners.lg),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              layoutBuilder: (current, previous) => Stack(
                alignment: AlignmentDirectional.centerStart,
                children: [...previous, if (current != null) current],
              ),
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.25),
                    end: Offset.zero,
                  ).animate(a),
                  child: child,
                ),
              ),
              child: title,
            ),
            SizedBox(height: 3.h),
            Row(
              children: [
                if (copy.showMode) ...[
                  MushafTasmeeModeChip(
                    palette: palette,
                    mode: mode,
                    onTap: onMode,
                  ),
                  SizedBox(width: 6.w),
                ],
                Flexible(
                  child: Text(
                    copy.detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.labelSmall?.copyWith(
                      color: palette.onBrand.withValues(alpha: 0.82),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
