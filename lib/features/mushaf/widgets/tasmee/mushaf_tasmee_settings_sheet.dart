import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_tasmee_models.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tasmee_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_mode_list.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_model_tile.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_option_card.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_server_field.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_switch_tile.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Opens the tasmee settings.
Future<void> showMushafTasmeeSettings(BuildContext context) {
  return showMushafModal<void>(
    context,
    builder: (_) => const MushafTasmeeSettingsSheet(),
  );
}

/// Tasmee settings: the mode, showing the words, the engine (on the device
/// with its model, or a server with its address).
class MushafTasmeeSettingsSheet extends ConsumerWidget {
  const MushafTasmeeSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final status = ref.watch(
      mushafTasmeeSessionProvider.select((s) => s.status),
    );
    final notifier = ref.read(mushafTasmeeSessionProvider.notifier);
    final tasmeeMode = status.mode == MushafTasmeeMode.tasmee;
    final offline = status.engine == MushafTasmeeEngineKind.offline;

    return MushafSheet(
      title: context.l10n.qRecitationSettings,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _label(context, palette, context.l10n.qMode),
          const MushafTasmeeModeList(),
          SizedBox(height: context.insets.md),
          MushafTasmeeSwitchTile(
            palette: palette,
            icon: HugeIcons.strokeRoundedView,
            title: context.l10n.qShowWords,
            subtitle: tasmeeMode
                ? context.l10n.qShowAllThePageS
                : context.l10n.qWordsAreAlwaysShownIn,
            value: status.showAllWords,
            onChanged:
                tasmeeMode && status.session != MushafTasmeeSession.recording
                ? (_) => notifier.toggleWords()
                : null,
          ),
          SizedBox(height: context.insets.lg),
          _label(context, palette, context.l10n.qEngine),
          MushafTasmeeOptionCard(
            palette: palette,
            icon: HugeIcons.strokeRoundedSmartPhone01,
            title: context.l10n.qOnThePhone,
            subtitle: context.l10n.qWorksOfflineAndMarksWords,
            selected: offline,
            onTap: status.busy
                ? null
                : () => notifier.setEngine(MushafTasmeeEngineKind.offline),
          ),
          SizedBox(height: context.insets.sm),
          MushafTasmeeOptionCard(
            palette: palette,
            icon: HugeIcons.strokeRoundedCloudServer,
            title: context.l10n.qServer,
            subtitle: context.l10n.qChecksTheRecitationAfterYou,
            selected: !offline,
            onTap: status.busy
                ? null
                : () => notifier.setEngine(MushafTasmeeEngineKind.online),
          ),
          SizedBox(height: context.insets.sm),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: offline
                ? const MushafTasmeeModelTile()
                : const MushafTasmeeServerField(),
          ),
          SizedBox(height: context.insets.md),
          Text(
            context.l10n.qAutomaticCorrectionCanBeWrong2,
            textAlign: TextAlign.center,
            style: context.textStyles.labelSmall?.copyWith(
              color: palette.inkMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(BuildContext context, MushafPalette palette, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.insets.sm),
      child: Text(
        text,
        style: context.textStyles.labelLarge?.copyWith(
          color: palette.inkMuted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
