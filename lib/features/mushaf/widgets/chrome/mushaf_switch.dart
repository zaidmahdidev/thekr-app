import 'package:flutter/material.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';

/// The app's switch, as in the settings screen, so the reader's switches
/// look like every other switch in the app.
class MushafSwitch extends StatelessWidget {
  const MushafSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Switch.adaptive(
      value: value,
      activeThumbColor: context.colors.primary,
      activeTrackColor: context.colors.primary.withValues(alpha: 0.5),
      onChanged: onChanged,
    );
  }
}
