import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/settings/providers/settings_provider.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// Zoom in / zoom out buttons for an app bar, changing the same app-wide font
/// size the adhkar screens use.
List<Widget> umrahFontActions(WidgetRef ref) {
  void change(double delta) {
    final current = ref.read(settingsProvider).fontSize;
    final next = (current + delta).clamp(
      SettingsState.minFontSize,
      SettingsState.maxFontSize,
    );
    if (next != current) {
      ref.read(settingsProvider.notifier).updateFontSize(next);
    }
  }

  return [
    IconButton(
      tooltip: AppLanguage.l10n.qLargerText,
      icon: const AppIcon(HugeIcons.strokeRoundedZoomIn),
      onPressed: () => change(SettingsState.fontSizeStep),
    ),
    IconButton(
      tooltip: AppLanguage.l10n.qSmallerText,
      icon: const AppIcon(HugeIcons.strokeRoundedZoomOut),
      onPressed: () => change(-SettingsState.fontSizeStep),
    ),
  ];
}
