import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';

/// The reader's one confirmation for a destructive action (deleting a
/// collection, a note, downloads, the tasmee model). Every confirmation
/// looks the same and follows the reading theme. True when confirmed.
Future<bool> showMushafConfirm(
  BuildContext context, {
  required String title,
  String? message,
  String confirmLabel = 'حذف',
}) async {
  final ok = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => MushafConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
    ),
  );
  return ok ?? false;
}

/// A rounded card: a red bin in a soft circle, the question, an optional
/// line on what follows, and «إلغاء» / the action side by side, the action
/// in red.
class MushafConfirmDialog extends ConsumerWidget {
  const MushafConfirmDialog({
    super.key,
    required this.title,
    required this.confirmLabel,
    this.message,
  });

  final String title;
  final String? message;
  final String confirmLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final danger = context.colors.error;
    final radius = BorderRadius.circular(context.corners.lg);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: palette.surface,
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
                  color: danger.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: AppIcon(
                    HugeIcons.strokeRoundedDelete02,
                    size: 24.sp,
                    color: danger,
                  ),
                ),
              ),
              SizedBox(height: context.insets.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.textStyles.titleMedium?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (message != null) ...[
                SizedBox(height: context.insets.sm),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: palette.inkMuted,
                    height: 1.6,
                  ),
                ),
              ],
              SizedBox(height: context.insets.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.ink,
                        side: BorderSide(
                          color: palette.inkMuted.withValues(alpha: 0.3),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(borderRadius: radius),
                      ),
                      child: Text(
                        'إلغاء',
                        style: context.textStyles.labelLarge?.copyWith(
                          color: palette.ink,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: context.insets.sm),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: FilledButton.styleFrom(
                        backgroundColor: danger,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(borderRadius: radius),
                      ),
                      child: Text(
                        confirmLabel,
                        style: context.textStyles.labelLarge?.copyWith(
                          color: palette.onBrand,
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
