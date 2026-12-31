import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/extensions/extensions.dart';
import 'package:thekr_app/core/widgets/thikr_card.dart';
import 'package:thekr_app/features/azkar/models/user_thikr.dart';
import 'package:thekr_app/features/azkar/providers/user_azkar_provider.dart';
import 'package:thekr_app/features/azkar/widgets/add_thikr_sheet.dart';

import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

class UserThikrCard extends ConsumerWidget {
  final UserThikr thikr;

  const UserThikrCard({super.key, required this.thikr});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ThikrCard(
      text: thikr.text,
      footnote: thikr.description,
      actions: [
        ThikrAction(
          icon: HugeIcons.strokeRoundedEdit02,
          tooltip: context.l10n.qEdit,
          onTap: () => _showEditSheet(context),
        ),
        ThikrAction(
          icon: HugeIcons.strokeRoundedDelete02,
          tooltip: context.l10n.commonDelete,
          color: context.colors.error,
          onTap: () => _confirmDelete(context, ref),
        ),
        ...ThikrAction.copyAndShare(
          context,
          ref,
          text: thikr.text,
          footnote: thikr.description,
          isCustomText: true,
          copiedMessage: context.l10n.qDhikrCopied,
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    context.showConfirmDialog(
      title: context.l10n.misbahaDeleteTitle,
      message: context.l10n.qAreYouSureYouWant,
      confirmLabel: context.l10n.commonDelete,
      onYes: () {
        ref.read(userAzkarProvider.notifier).deleteThikr(thikr.id);
        context.pop();
      },
    );
  }

  void _showEditSheet(BuildContext context) {
    context.showSheet(
      title: context.l10n.qEditDhikr,
      child: AddThikrSheet(existingThikr: thikr),
    );
  }
}
