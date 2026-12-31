import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Floating label at the top while testing: says what is going on and ends
/// the test with one tap.
class MushafTasmeeExit extends StatelessWidget {
  const MushafTasmeeExit({
    super.key,
    required this.palette,
    required this.onExit,
  });

  final MushafPalette palette;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(top: 4.h),
          child: Material(
            color: palette.brand,
            elevation: 4,
            borderRadius: BorderRadius.circular(context.corners.xl),
            child: InkWell(
              borderRadius: BorderRadius.circular(context.corners.xl),
              onTap: onExit,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.insets.md,
                  vertical: 6.h,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppIcon(
                      HugeIcons.strokeRoundedMic01,
                      size: 16.sp,
                      color: palette.onBrand,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      context.l10n.qRecitationMode,
                      style: context.textStyles.labelLarge?.copyWith(
                        color: palette.onBrand,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: context.insets.sm),
                    AppIcon(
                      HugeIcons.strokeRoundedCancel01,
                      size: 16.sp,
                      color: palette.onBrand,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
