import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/widgets/app_button.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';

/// The reader's buttons: [primary] (filled, the main action of a sheet or
/// card) or [secondary] (outlined, the alternative).
enum MushafButtonKind { primary, secondary }

/// The app's own button ([AppButton]: its size, corners, press animation,
/// shadow and loading state), in the reading theme's colours, so the reader
/// looks like the rest of the app on every reading theme.
class MushafButton extends ConsumerWidget {
  const MushafButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = MushafButtonKind.primary,
    this.busy = false,
    this.expand = true,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final AppIconData? icon;
  final MushafButtonKind kind;

  /// Working (e.g. making an image): the button shows a spinner.
  final bool busy;

  /// Takes the width it is given (false: as wide as its label).
  final bool expand;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final primary = kind == MushafButtonKind.primary;
    return AppButton(
      text: label,
      onTap: onPressed,
      icon: icon,
      isLoading: busy,
      size: AppButtonSize.medium,
      isFullWidth: expand,
      variant: primary ? AppButtonVariant.primary : AppButtonVariant.outline,
      customColor: palette.brand,
      customTextColor: primary ? palette.onBrand : palette.brand,
    );
  }
}
