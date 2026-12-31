import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_downloads_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_downloads_sheet.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Row that opens the recitation downloads, with what is saved (or the
/// download running) at a glance.
class MushafDownloadsTile extends ConsumerWidget {
  const MushafDownloadsTile({super.key, required this.palette});

  final MushafPalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = ref.watch(mushafDownloadsProvider.select((s) => s.job));
    final saved = ref.watch(mushafSavedSurahsProvider);
    final count = saved.values.fold<int>(0, (n, l) => n + l.length);

    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(context.corners.lg),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.corners.lg),
        ),
        onTap: () => showMushafDownloads(context),
        leading: AppIcon(
          HugeIcons.strokeRoundedDownload04,
          size: 22.sp,
          color: palette.brand,
        ),
        title: Text(
          context.l10n.qDownloadRecitations,
          style: context.textStyles.titleSmall?.copyWith(
            color: palette.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          job != null
              ? context.l10n.downloadingPercent(AppDigits.of((job.progress * 100).round()))
              : count == 0
              ? context.l10n.qToListenOffline
              : context.l10n.surahsDownloaded(count),
          style: context.textStyles.labelSmall?.copyWith(
            color: palette.inkMuted,
          ),
        ),
        trailing: AppIcon(
          HugeIcons.strokeRoundedArrowRight01,
          size: 18.sp,
          color: palette.inkMuted,
        ),
      ),
    );
  }
}
