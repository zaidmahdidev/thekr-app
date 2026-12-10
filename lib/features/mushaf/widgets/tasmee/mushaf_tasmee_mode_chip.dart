import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_tasmee_models.dart';

/// The current tasmee mode on the bar, as a small pill; a tap opens the
/// mode picker.
class MushafTasmeeModeChip extends StatelessWidget {
  const MushafTasmeeModeChip({
    super.key,
    required this.palette,
    required this.mode,
    required this.onTap,
  });

  final MushafPalette palette;
  final MushafTasmeeMode mode;

  /// Null while the mode cannot change (a session is running).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.xl);
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: onTap == null ? 0.6 : 1,
      child: Material(
        color: palette.onBrand.withValues(alpha: 0.16),
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(8.w, 2.h, 4.w, 2.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  mode.title,
                  style: context.textStyles.labelSmall?.copyWith(
                    color: palette.onBrand,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                AppIcon(
                  HugeIcons.strokeRoundedArrowDown01,
                  size: 14.sp,
                  color: palette.onBrand,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
