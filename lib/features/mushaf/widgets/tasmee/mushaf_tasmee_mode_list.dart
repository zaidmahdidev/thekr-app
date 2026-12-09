import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_tasmee_models.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tasmee_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_option_card.dart';

/// Icon of each tasmee mode.
AppIconData mushafTasmeeModeIcon(MushafTasmeeMode mode) => switch (mode) {
  MushafTasmeeMode.tasmee => HugeIcons.strokeRoundedViewOff,
  MushafTasmeeMode.corrector => HugeIcons.strokeRoundedTaskDone02,
  MushafTasmeeMode.teacher => HugeIcons.strokeRoundedTeacher,
};

/// The three tasmee modes as cards; picking one switches at once.
class MushafTasmeeModeList extends ConsumerWidget {
  const MushafTasmeeModeList({super.key, this.onPicked});

  /// Called after a mode is picked (the picker sheet closes on it).
  final VoidCallback? onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final session = ref.watch(mushafTasmeeSessionProvider);
    final notifier = ref.read(mushafTasmeeSessionProvider.notifier);
    final current = session.status.mode;
    final locked =
        session.status.session == MushafTasmeeSession.preparing ||
        session.status.session == MushafTasmeeSession.processing;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final mode in MushafTasmeeMode.values) ...[
          if (mode != MushafTasmeeMode.values.first)
            SizedBox(height: context.insets.sm),
          MushafTasmeeOptionCard(
            palette: palette,
            icon: mushafTasmeeModeIcon(mode),
            title: mode.title,
            subtitle: mode.description,
            selected: mode == current,
            onTap: locked
                ? null
                : () {
                    notifier.setMode(mode);
                    onPicked?.call();
                  },
          ),
        ],
      ],
    );
  }
}
