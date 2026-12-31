import 'package:flutter/material.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_mode_list.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Opens the tasmee mode picker (from the mode chip of the bar).
Future<void> showMushafTasmeeModes(BuildContext context) {
  return showMushafModal<void>(
    context,
    builder: (_) => const MushafTasmeeModeSheet(),
  );
}

/// Picks how the test runs; it closes on the choice.
class MushafTasmeeModeSheet extends StatelessWidget {
  const MushafTasmeeModeSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return MushafSheet(
      title: context.l10n.qRecitationMode2,
      subtitle: context.l10n.qTheRecitationStartsOverWhen,
      child: MushafTasmeeModeList(
        onPicked: () => Navigator.of(context).maybePop(),
      ),
    );
  }
}
