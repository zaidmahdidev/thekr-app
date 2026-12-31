import 'package:flutter/material.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_switch.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// «بحث مطابق»: match whole words only. The whole row is the touch target.
class MushafSearchWholeWordToggle extends StatelessWidget {
  const MushafSearchWholeWordToggle({
    super.key,
    required this.value,
    required this.palette,
    required this.onChanged,
  });

  final bool value;
  final MushafPalette palette;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: context.l10n.qExactMatch,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(context.corners.md),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.qExactMatch,
                style: context.textStyles.labelLarge?.copyWith(
                  color: value ? palette.brand : palette.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 4.w),
              Transform.scale(
                scale: 0.8,
                child: MushafSwitch(value: value, onChanged: onChanged),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
