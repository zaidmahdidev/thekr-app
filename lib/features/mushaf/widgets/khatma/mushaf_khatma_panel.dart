import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_khatma_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/khatma/mushaf_khatma_card.dart';
import 'package:thekr_app/features/mushaf/widgets/khatma/mushaf_khatma_details_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/khatma/mushaf_khatma_format.dart';
import 'package:thekr_app/features/mushaf/widgets/khatma/mushaf_new_khatma_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_button.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// «الختمات» in the bookmarks drawer: each active khatma with today's
/// portion, a button for a new one, and the khatmas already read through.
class MushafKhatmaPanel extends ConsumerStatefulWidget {
  const MushafKhatmaPanel({
    super.key,
    required this.palette,
    required this.onReadPage,
  });

  final MushafPalette palette;

  /// Closes the drawer and opens the reader on the page.
  final ValueChanged<int> onReadPage;

  @override
  ConsumerState<MushafKhatmaPanel> createState() => _MushafKhatmaPanelState();
}

class _MushafKhatmaPanelState extends ConsumerState<MushafKhatmaPanel> {
  @override
  void initState() {
    super.initState();
    // A new day since the last visit: set today's portions.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(mushafKhatmaProvider.notifier).rollDay();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final all = ref.watch(mushafKhatmaProvider);
    final active = [
      for (final k in all)
        if (!k.finished) k,
    ];
    final finished = [
      for (final k in all)
        if (k.finished) k,
    ]..sort((a, b) => b.finishedAt!.compareTo(a.finishedAt!));

    return ListView(
      padding: EdgeInsets.fromLTRB(
        context.insets.md,
        context.insets.md,
        context.insets.md,
        90.h,
      ),
      children: [
        if (active.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: context.insets.lg),
            child: Column(
              children: [
                AppIcon(
                  HugeIcons.strokeRoundedQuran01,
                  size: 44.sp,
                  color: palette.brand.withValues(alpha: 0.6),
                ),
                SizedBox(height: context.insets.sm),
                Text(
                  context.l10n.qCompleteTheQuranWithA,
                  style: context.textStyles.titleSmall?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  context.l10n.khatmaPanelHint,
                  textAlign: TextAlign.center,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: palette.inkMuted,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        for (final k in active) ...[
          MushafKhatmaCard(
            key: ValueKey(k.id),
            khatma: k,
            palette: palette,
            onRead: widget.onReadPage,
            onOpen: () => showKhatmaDetails(context, k.id),
          ),
          SizedBox(height: context.insets.sm),
        ],
        MushafButton(
          label: context.l10n.qNewKhatma,
          onPressed: () => showNewKhatmaSheet(context),
          icon: HugeIcons.strokeRoundedAdd01,
          kind: MushafButtonKind.secondary,
        ),
        if (finished.isNotEmpty) ...[
          SizedBox(height: context.insets.lg),
          Text(
            context.l10n.qKhatmasYouCompleted,
            style: context.textStyles.labelLarge?.copyWith(
              color: palette.inkMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 6.h),
          for (final k in finished)
            Padding(
              padding: EdgeInsets.only(bottom: 6.h),
              child: Material(
                color: palette.card,
                borderRadius: BorderRadius.circular(context.corners.lg),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.corners.lg),
                  ),
                  onTap: () => showKhatmaDetails(context, k.id),
                  leading: AppIcon(
                    HugeIcons.strokeRoundedCheckmarkBadge01,
                    color: palette.brand,
                  ),
                  title: Text(
                    k.name,
                    style: context.textStyles.titleSmall?.copyWith(
                      color: palette.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    context.l10n.finishedOn(MushafKhatmaFormat.date(k.finishedAt!)),
                    style: context.textStyles.labelSmall?.copyWith(
                      color: palette.inkMuted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
