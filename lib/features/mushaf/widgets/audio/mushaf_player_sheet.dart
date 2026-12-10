import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_audio_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_ayah_picker.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_reciter_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_stepper.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_verse_seek_bar.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_switch.dart';

/// Opens the full player of the running recitation.
Future<void> showMushafPlayer(BuildContext context) {
  return showMushafModal<void>(context, builder: (_) => const _PlayerSheet());
}

/// Everything about the running recitation, all changeable while it plays:
/// the verse (slider over the range), position in the verse, transport,
/// speed, repeats and reciter.
class _PlayerSheet extends ConsumerWidget {
  const _PlayerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final audio = ref.watch(mushafAudioProvider);
    final notifier = ref.read(mushafAudioProvider.notifier);
    final plan = audio.plan;

    // The recitation ended while the sheet was open.
    if (plan == null) {
      return MushafSheet(
        title: 'الاستماع',
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: context.insets.lg),
          child: Text(
            'انتهت التلاوة',
            textAlign: TextAlign.center,
            style: context.textStyles.titleSmall?.copyWith(
              color: palette.inkMuted,
            ),
          ),
        ),
      );
    }

    final current = MushafEngine.ayah(audio.currentUq ?? plan.fromUq);
    final first = MushafEngine.ayah(plan.fromUq);
    final last = MushafEngine.ayah(plan.toUq);
    String label(dynamic a) => a == null
        ? ''
        : '${MushafEngine.surah(a.surah)?.plainName ?? ''} ${AppDigits.of(a.number)}';

    return MushafSheet(
      title: current == null
          ? 'الاستماع'
          : 'سورة ${MushafEngine.surah(current.surah)?.plainName ?? ''} · آية ${AppDigits.of(current.number)}',
      subtitle: audio.reciter.name,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The verse: picked the way the index picks one. A verse inside
          // the passage is jumped to; one outside starts a new passage from
          // it to the end of its surah, keeping reciter, speed and repeats.
          _Card(
            palette: palette,
            icon: HugeIcons.strokeRoundedBookOpen01,
            title: label(current),
            subtitle: plan.length > 1
                ? 'من ${label(first)} إلى ${label(last)}'
                : 'آية واحدة',
            onTap: () async {
              final picked = await showMushafAyahPicker(
                context,
                initialUq: audio.currentUq ?? plan.fromUq,
                title: 'الانتقال إلى آية',
              );
              if (picked != null) await notifier.goTo(picked);
            },
          ),
          SizedBox(height: context.insets.sm),
          MushafVerseSeekBar(
            color: palette.accent,
            track: palette.accent.withValues(alpha: 0.18),
            text: palette.inkMuted,
            steps: true,
          ),
          SizedBox(height: context.insets.sm),
          _Transport(palette: palette),
          SizedBox(height: context.insets.md),
          Text(
            'السرعة',
            style: context.textStyles.labelLarge?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 6.h),
          SegmentedButton<double>(
            segments: [
              for (final s in kMushafSpeeds)
                ButtonSegment(
                  value: s,
                  label: Text('×${s.toString().replaceAll('.0', '')}'),
                ),
            ],
            selected: {audio.speed},
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              foregroundColor: palette.ink,
              selectedForegroundColor: palette.onBrand,
              selectedBackgroundColor: palette.brand,
              side: BorderSide(color: palette.brand.withValues(alpha: 0.4)),
            ),
            onSelectionChanged: (s) => notifier.setSpeed(s.first),
          ),
          SizedBox(height: context.insets.md),
          MushafStepper(
            palette: palette,
            title: 'تكرار كل آية',
            value: plan.ayahRepeat,
            min: 1,
            max: 20,
            format: (v) => v == 1 ? 'مرة' : '${AppDigits.of(v)} مرات',
            onChanged: (v) => notifier.setRepeats(ayahRepeat: v),
          ),
          SizedBox(height: context.insets.sm),
          MushafStepper(
            palette: palette,
            title: 'تكرار المقطع',
            value: plan.rangeRepeat == 0 ? 1 : plan.rangeRepeat,
            min: 1,
            max: 20,
            format: (v) => plan.rangeRepeat == 0
                ? 'بلا توقف'
                : v == 1
                ? 'مرة'
                : '${AppDigits.of(v)} مرات',
            onChanged: (v) => notifier.setRepeats(rangeRepeat: v),
          ),
          _EndlessRow(
            palette: palette,
            value: plan.rangeRepeat == 0,
            onChanged: (on) => notifier.setRepeats(rangeRepeat: on ? 0 : 1),
          ),
          SizedBox(height: context.insets.sm),
          _Card(
            palette: palette,
            icon: HugeIcons.strokeRoundedMic01,
            title: audio.reciter.name,
            subtitle: audio.reciter.style,
            onTap: () async {
              final picked = await showMushafReciters(context);
              if (picked != null) await notifier.setReciter(picked);
            },
          ),
        ],
      ),
    );
  }
}

class _Transport extends ConsumerWidget {
  const _Transport({required this.palette});

  final MushafPalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(mushafAudioProvider);
    final notifier = ref.read(mushafAudioProvider.notifier);

    Widget side(AppIconData icon, String tip, VoidCallback onTap) => IconButton(
      tooltip: tip,
      onPressed: onTap,
      icon: AppIcon(icon, size: 26.sp, color: palette.ink),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        side(HugeIcons.strokeRoundedStop, 'إنهاء', () {
          notifier.stop();
          Navigator.of(context).maybePop();
        }),
        SizedBox(width: context.insets.sm),
        // Reading runs right to left: the previous verse is on the right
        // (arrow pointing right), the next one on the left.
        side(HugeIcons.strokeRoundedNext, 'الآية السابقة', notifier.previous),
        SizedBox(width: context.insets.sm),
        Material(
          color: palette.brand,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: notifier.togglePause,
            child: SizedBox.square(
              dimension: 64.w,
              child: audio.loading
                  ? Padding(
                      padding: EdgeInsets.all(20.w),
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: palette.onBrand,
                      ),
                    )
                  : AppIcon(
                      audio.playing
                          ? HugeIcons.strokeRoundedPause
                          : HugeIcons.strokeRoundedPlay,
                      size: 30.sp,
                      color: palette.onBrand,
                    ),
            ),
          ),
        ),
        SizedBox(width: context.insets.sm),
        side(HugeIcons.strokeRoundedPrevious, 'الآية التالية', notifier.next),
        // Mirror of the stop button, so play sits in the middle.
        SizedBox(width: context.insets.sm),
        ExcludeSemantics(
          child: IgnorePointer(
            child: Opacity(
              opacity: 0,
              child: side(HugeIcons.strokeRoundedStop, '', () {}),
            ),
          ),
        ),
      ],
    );
  }
}

/// A tappable row of the player (verse, reciter) with «تغيير» at its end.
class _Card extends StatelessWidget {
  const _Card({
    required this.palette,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final MushafPalette palette;
  final AppIconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.lg);
    return Material(
      color: palette.card,
      borderRadius: radius,
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: radius),
        onTap: onTap,
        leading: AppIcon(icon, color: palette.brand),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textStyles.titleSmall?.copyWith(
            color: palette.ink,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textStyles.labelSmall?.copyWith(
            color: palette.inkMuted,
          ),
        ),
        trailing: Text(
          'تغيير',
          style: context.textStyles.labelLarge?.copyWith(color: palette.brand),
        ),
      ),
    );
  }
}

/// «تكرار المقطع بلا توقف»: the passage plays again and again until stopped.
class _EndlessRow extends StatelessWidget {
  const _EndlessRow({
    required this.palette,
    required this.value,
    required this.onChanged,
  });

  final MushafPalette palette;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(context.corners.md),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'تكرار المقطع بلا توقف',
                style: context.textStyles.labelLarge?.copyWith(
                  color: palette.ink,
                ),
              ),
            ),
            MushafSwitch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}
