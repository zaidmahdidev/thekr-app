import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_switch.dart';

/// An on/off setting of the tasmee sheet, like the reading settings' rows.
class MushafTasmeeSwitchTile extends StatelessWidget {
  const MushafTasmeeSwitchTile({
    super.key,
    required this.palette,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final MushafPalette palette;
  final AppIconData icon;
  final String title;
  final String subtitle;
  final bool value;

  /// Null while the setting cannot change.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.lg);
    final change = onChanged;
    return Material(
      color: palette.card,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: change == null ? null : () => change(!value),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.insets.md,
            vertical: 8.h,
          ),
          child: Row(
            children: [
              AppIcon(icon, size: 22.sp, color: palette.brand),
              SizedBox(width: context.insets.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.textStyles.titleSmall?.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: context.textStyles.labelSmall?.copyWith(
                        color: palette.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              MushafSwitch(value: value, onChanged: change),
            ],
          ),
        ),
      ),
    );
  }
}
