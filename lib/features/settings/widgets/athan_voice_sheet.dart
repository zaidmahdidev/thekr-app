import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_bottom_sheet.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/settings/models/athan_voice.dart';
import 'package:thekr_app/features/settings/providers/athan_voice_provider.dart';
import 'package:thekr_app/features/settings/services/athan_preview_player.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Opens the list of muezzins: tap the play button to listen, tap the row to
/// choose. The sound stops when the sheet is closed.
Future<void> showAthanVoiceSheet(BuildContext context, WidgetRef ref) async {
  final player = ref.read(athanPreviewProvider);
  await AppBottomSheet.show<void>(
    context: context,
    title: context.l10n.athanVoice,
    // A height limit: without it the sheet fills the page, and the list inside
    // a column of unknown height cannot scroll.
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.6,
      ),
      child: const AthanVoiceList(),
    ),
  );
  await player.stop();
}

class AthanVoiceList extends ConsumerWidget {
  const AthanVoiceList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(athanVoiceProvider);
    final player = ref.watch(athanPreviewProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.l10n.athanVoiceHint,
          textAlign: TextAlign.center,
          style: context.textStyles.bodySmall?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        SizedBox(height: context.insets.md),
        Flexible(
          child: ValueListenableBuilder<String?>(
            valueListenable: player.playing,
            builder: (context, playingId, _) => ListView(
              shrinkWrap: true,
              children: [
                for (final voice in athanVoices)
                  _VoiceRow(
                    voice: voice,
                    selected: voice.id == chosen.id,
                    playing: voice.id == playingId,
                    onChoose: () =>
                        ref.read(athanVoiceProvider.notifier).select(voice),
                    onPlay: () => player.toggle(voice),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _VoiceRow extends StatelessWidget {
  const _VoiceRow({
    required this.voice,
    required this.selected,
    required this.playing,
    required this.onChoose,
    required this.onPlay,
  });

  final AthanVoice voice;
  final bool selected;
  final bool playing;
  final VoidCallback onChoose;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Material(
        color: selected
            ? colors.primary.withValues(alpha: 0.1)
            : colors.primary.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(context.corners.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(context.corners.lg),
          onTap: onChoose,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.insets.md,
              vertical: context.insets.sm,
            ),
            child: Row(
              children: [
                AppIcon(
                  selected
                      ? HugeIcons.strokeRoundedRadioButton
                      : HugeIcons.strokeRoundedCircle,
                  size: 22.sp,
                  color: selected ? colors.primary : colors.textSecondary,
                ),
                SizedBox(width: context.insets.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        voice.label,
                        style: context.textStyles.bodyLarge?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                      if (selected)
                        Text(
                          context.l10n.commonSelected,
                          style: context.textStyles.bodySmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: playing ? context.l10n.commonStop : context.l10n.commonListen,
                  onPressed: onPlay,
                  style: IconButton.styleFrom(
                    backgroundColor: colors.primary.withValues(alpha: 0.12),
                  ),
                  icon: AppIcon(
                    playing
                        ? HugeIcons.strokeRoundedPause
                        : HugeIcons.strokeRoundedPlay,
                    size: 22.sp,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
