import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/widgets/custom_dialog.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// Confirms a destructive action in the reader (deleting a collection, a
/// note, downloads, the tasmee model) with the app's one confirmation
/// dialog, in the reading theme's colours. True when confirmed.
Future<bool> showMushafConfirm(
  BuildContext context, {
  required String title,
  String? message,
  String? confirmLabel,
}) async {
  final palette = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(mushafPaletteProvider);
  final ok = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (dialog) => CustomDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel ?? AppLanguage.l10n.commonDelete,
      onYes: () => Navigator.of(dialog).pop(true),
      onCancel: () => Navigator.of(dialog).pop(false),
      colors: CustomDialogColors(
        surface: palette.surface,
        text: palette.ink,
        textMuted: palette.inkMuted,
        accent: palette.brand,
        onAccent: palette.onBrand,
      ),
    ),
  );
  return ok ?? false;
}
