import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/core/widgets/app_bottom_sheet.dart';
import 'package:thekr_app/core/widgets/custom_dialog.dart';

extension UIExtension on BuildContext {
  /// Shows the app's confirmation dialog ([CustomDialog]). [onYes] closes
  /// it itself; cancelling closes it unless [onCancel] is given.
  Future<T?> showConfirmDialog<T>({
    required String title,
    String? message,
    required VoidCallback onYes,
    VoidCallback? onCancel,
    String confirmLabel = 'تأكيد',
    AppIconData icon = HugeIcons.strokeRoundedDelete02,
    bool destructive = true,
  }) {
    return showDialog<T>(
      context: this,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => CustomDialog(
        title: title,
        message: message,
        onYes: onYes,
        onCancel: onCancel ?? () => Navigator.pop(context),
        confirmLabel: confirmLabel,
        icon: icon,
        destructive: destructive,
      ),
    );
  }

  Future<T?> showSheet<T>({
    required Widget child,
    String? title,
    bool showHandle = true,
    bool showBackgroundOrnament = true,
  }) {
    return AppBottomSheet.show<T>(
      context: this,
      title: title,
      showHandle: showHandle,
      showBackgroundOrnament: showBackgroundOrnament,
      child: child,
    );
  }

  void pop<T>([T? result]) => Navigator.pop(this, result);
}
