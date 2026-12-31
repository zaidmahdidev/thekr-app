import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Colours of a [CustomDialog] when it must follow something other than the
/// app theme (the Quran reader's reading theme).
class CustomDialogColors {
  final Color surface;
  final Color text;
  final Color textMuted;

  /// Accent of a non-destructive action.
  final Color accent;
  final Color onAccent;

  const CustomDialogColors({
    required this.surface,
    required this.text,
    required this.textMuted,
    required this.accent,
    required this.onAccent,
  });
}

/// The app's one confirmation dialog: an icon in a soft circle, the
/// question, an optional line on what follows, and «إلغاء» / the action
/// side by side. A destructive action is red, any other the brand colour.
class CustomDialog extends StatelessWidget {
  final String title;
  final String? message;
  final VoidCallback onYes;
  final VoidCallback onCancel;

  /// The action's own word («حذف», «تصفير», «تسجيل الخروج»…).
  /// The confirm button's text; «Confirm» in the app's language when null.
  final String? confirmLabel;
  final AppIconData icon;

  /// Deleting or losing something: the icon and the action turn red.
  final bool destructive;

  /// Null: the app theme.
  final CustomDialogColors? colors;

  const CustomDialog({
    super.key,
    required this.title,
    this.message,
    required this.onYes,
    required this.onCancel,
    this.confirmLabel,
    this.icon = HugeIcons.strokeRoundedDelete02,
    this.destructive = true,
    this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.colors;
    final surface = colors?.surface ?? app.surface;
    final text = colors?.text ?? app.textPrimary;
    final muted = colors?.textMuted ?? app.textSecondary;
    final accent = destructive ? app.error : colors?.accent ?? app.primary;
    final scheme = Theme.of(context).colorScheme;
    final onAccent = destructive
        ? scheme.onError
        : colors?.onAccent ?? scheme.onPrimary;
    final radius = BorderRadius.circular(context.corners.lg);

    return Directionality(
      textDirection: Directionality.of(context),
      child: Dialog(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 32.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.corners.xl),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            context.insets.lg,
            context.insets.lg,
            context.insets.lg,
            context.insets.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52.w,
                height: 52.w,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: AppIcon(icon, size: 24.sp, color: accent),
                ),
              ),
              SizedBox(height: context.insets.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.textStyles.titleMedium?.copyWith(
                  color: text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (message != null) ...[
                SizedBox(height: context.insets.sm),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: muted,
                    height: 1.6,
                  ),
                ),
              ],
              SizedBox(height: context.insets.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onCancel,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: text,
                        side: BorderSide(color: muted.withValues(alpha: 0.3)),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(borderRadius: radius),
                      ),
                      child: Text(
                        context.l10n.commonCancel,
                        style: context.textStyles.labelLarge?.copyWith(
                          color: text,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: context.insets.sm),
                  Expanded(
                    child: FilledButton(
                      onPressed: onYes,
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(borderRadius: radius),
                      ),
                      child: Text(
                        confirmLabel ?? context.l10n.commonConfirm,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.labelLarge?.copyWith(
                          color: onAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
