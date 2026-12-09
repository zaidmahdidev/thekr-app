import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';

/// Icon button of the tasmee bar: a generous touch target, a soft press
/// highlight, an "on" state, and a faded look while unavailable.
class MushafTasmeeIconButton extends StatelessWidget {
  const MushafTasmeeIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
    this.active = false,
  });

  final AppIconData icon;
  final String tooltip;
  final Color color;

  /// Null while the action is unavailable.
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 22.r,
        child: SizedBox(
          width: 40.w,
          height: 44.w,
          child: Center(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: enabled ? 1 : 0.4,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: active ? color.withValues(alpha: 0.2) : null,
                  shape: BoxShape.circle,
                ),
                child: AppIcon(icon, size: 21.sp, color: color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
