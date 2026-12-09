import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';

/// Icon button of the reader bars: a generous touch target, a soft press
/// highlight and a light tick on tap.
class MushafBarButton extends StatelessWidget {
  const MushafBarButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
    this.active = false,
    this.activeColor,
  });

  final AppIconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;
  final bool active;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final tint = active ? (activeColor ?? color) : color;
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: () {
          onTap();
        },
        radius: 24.r,
        child: SizedBox(
          width: 44.w,
          height: 44.w,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: EdgeInsets.all(6.w),
              decoration: BoxDecoration(
                color: active ? tint.withValues(alpha: 0.18) : null,
                shape: BoxShape.circle,
              ),
              child: AppIcon(icon, size: 22.sp, color: tint),
            ),
          ),
        ),
      ),
    );
  }
}
