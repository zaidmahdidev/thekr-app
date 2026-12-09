import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';

/// Asks the user to confirm a destructive action; true when confirmed.
Future<bool> showMushafConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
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

class MushafConfirmDialog extends ConsumerWidget {
  const MushafConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
  });

  final String title;
  final String message;
  final String confirmLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final danger = context.colors.error;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.corners.xl),
        ),
        title: Text(
          title,
          style: context.textStyles.titleMedium?.copyWith(
            color: palette.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          message,
          style: context.textStyles.bodyMedium?.copyWith(
            color: palette.inkMuted,
            height: 1.6,
          ),
        ),
        actionsPadding: EdgeInsets.fromLTRB(
          context.insets.md,
          0,
          context.insets.md,
          context.insets.md,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'إلغاء',
              style: context.textStyles.labelLarge?.copyWith(
                color: palette.inkMuted,
              ),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: danger,
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.corners.lg),
              ),
            ),
            child: Text(
              confirmLabel,
              style: context.textStyles.labelLarge?.copyWith(
                color: palette.onBrand,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
