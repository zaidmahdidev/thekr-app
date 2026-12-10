import 'package:flutter/material.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_downloads_tile.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_reciter_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_reciter.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_audio_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_ayah_picker.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_stepper.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_button.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_switch.dart';

/// Opens the recitation panel, starting from [startUq] (and up to [endUq],
/// by default the end of the surah).
Future<void> showMushafAudioPanel(
  BuildContext context, {
  required int startUq,
  int? endUq,
}) {
  return showMushafModal<void>(
    context,
    builder: (_) => MushafAudioPanel(startUq: startUq, endUq: endUq),
  );
}

/// Choose what to recite: from verse, to verse, how many times each verse,
/// how many times the range, speed and reciter. Everything is set before
/// pressing play, the way a memoriser works through a passage.
class MushafAudioPanel extends ConsumerStatefulWidget {
  const MushafAudioPanel({super.key, required this.startUq, this.endUq});

  final int startUq;
  final int? endUq;

  @override
  ConsumerState<MushafAudioPanel> createState() => _MushafAudioPanelState();
}

class _MushafAudioPanelState extends ConsumerState<MushafAudioPanel> {
  late int _from;
  late int _to;
  int _ayahRepeat = 1;
  int _rangeRepeat = 1;

  @override
  void initState() {
    super.initState();
    _from = widget.startUq;
    final current = ref.read(mushafAudioProvider).plan;
    if (current != null) {
      _ayahRepeat = current.ayahRepeat;
      _rangeRepeat = current.rangeRepeat;
    }
    _to = widget.endUq ?? _endOfSurah(_from);
  }

  int _endOfSurah(int uq) {
    final ayah = MushafEngine.ayah(uq);
    final surah = ayah == null ? null : MushafEngine.surah(ayah.surah);
    if (surah == null) return uq;
    return MushafEngine.ayahOf(surah.number, surah.ayahCount)?.uq ?? uq;
  }

  String _label(int uq) {
    final ayah = MushafEngine.ayah(uq);
    if (ayah == null) return '';
    final surah = MushafEngine.surah(ayah.surah);
    return '${surah?.plainName ?? ''} ${AppDigits.of(ayah.number)}';
  }

  Future<void> _pick({required bool from}) async {
    final picked = await showMushafAyahPicker(
      context,
      initialUq: from ? _from : _to,
      title: from ? 'من آية' : 'إلى آية',
      surahPicksEnd: !from,
    );
    if (picked == null) return;
    setState(() {
      if (from) {
        _from = picked;
        if (_to < _from) _to = _endOfSurah(_from);
      } else {
        _to = picked;
        if (_to < _from) _from = _to;
      }
    });
  }

  void _play() {
    ref
        .read(mushafAudioProvider.notifier)
        .play(
          MushafPlayPlan(
            fromUq: _from,
            toUq: _to,
            ayahRepeat: _ayahRepeat,
            rangeRepeat: _rangeRepeat,
          ),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final audio = ref.watch(mushafAudioProvider);
    final count = _to - _from + 1;

    return MushafSheet(
      title: 'الاستماع',
      footer: MushafButton(
        label: 'تشغيل',
        onPressed: _play,
        icon: HugeIcons.strokeRoundedPlay,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _Field(
                  palette: palette,
                  title: 'من',
                  value: _label(_from),
                  onTap: () => _pick(from: true),
                ),
              ),
              SizedBox(width: context.insets.sm),
              Expanded(
                child: _Field(
                  palette: palette,
                  title: 'إلى',
                  value: _label(_to),
                  onTap: () => _pick(from: false),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            count == 1
                ? 'آية واحدة'
                : count == 2
                ? 'آيتان'
                : '${AppDigits.of(count)} ${count <= 10 ? 'آيات' : 'آية'}',
            textAlign: TextAlign.center,
            style: context.textStyles.labelSmall?.copyWith(
              color: palette.inkMuted,
            ),
          ),
          SizedBox(height: context.insets.md),
          MushafStepper(
            palette: palette,
            title: 'تكرار كل آية',
            value: _ayahRepeat,
            min: 1,
            max: 20,
            format: (v) => v == 1 ? 'مرة' : '${AppDigits.of(v)} مرات',
            onChanged: (v) => setState(() => _ayahRepeat = v),
          ),
          SizedBox(height: context.insets.sm),
          MushafStepper(
            palette: palette,
            title: 'تكرار المقطع',
            value: _rangeRepeat == 0 ? 1 : _rangeRepeat,
            min: 1,
            max: 20,
            format: (v) => _rangeRepeat == 0
                ? 'بلا توقف'
                : v == 1
                ? 'مرة'
                : '${AppDigits.of(v)} مرات',
            onChanged: (v) => setState(() => _rangeRepeat = v),
          ),
          // The passage again and again, until stopped.
          InkWell(
            onTap: () =>
                setState(() => _rangeRepeat = _rangeRepeat == 0 ? 1 : 0),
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
                  MushafSwitch(
                    value: _rangeRepeat == 0,
                    onChanged: (on) =>
                        setState(() => _rangeRepeat = on ? 0 : 1),
                  ),
                ],
              ),
            ),
          ),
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
            onSelectionChanged: (s) =>
                ref.read(mushafAudioProvider.notifier).setSpeed(s.first),
          ),
          SizedBox(height: context.insets.md),
          _ReciterTile(palette: palette, reciter: audio.reciter),
          SizedBox(height: context.insets.sm),
          MushafDownloadsTile(palette: palette),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.palette,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final MushafPalette palette;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(context.corners.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(context.corners.lg),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.insets.md,
            vertical: 10.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.textStyles.labelSmall?.copyWith(
                  color: palette.inkMuted,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleSmall?.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  AppIcon(
                    HugeIcons.strokeRoundedArrowDown01,
                    size: 18.sp,
                    color: palette.inkMuted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReciterTile extends ConsumerWidget {
  const _ReciterTile({required this.palette, required this.reciter});

  final MushafPalette palette;
  final MushafReciter reciter;

  Future<void> _choose(BuildContext context, WidgetRef ref) async {
    final picked = await showMushafReciters(context);
    if (picked != null) {
      await ref.read(mushafAudioProvider.notifier).setReciter(picked);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(context.corners.lg),
      child: ListTile(
        onTap: () => _choose(context, ref),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.corners.lg),
        ),
        leading: AppIcon(HugeIcons.strokeRoundedMic01, color: palette.brand),
        title: Text(
          reciter.name,
          style: context.textStyles.titleSmall?.copyWith(
            color: palette.ink,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          reciter.style,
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
