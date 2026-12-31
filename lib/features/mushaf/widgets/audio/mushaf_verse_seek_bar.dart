import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_audio_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Where the recitation is in the verse, and a way to move in it: drag to
/// any point (the time follows the finger; the jump happens on release),
/// or step 5 seconds back or ahead. Elapsed time on one side, the verse's
/// length on the other.
class MushafVerseSeekBar extends ConsumerStatefulWidget {
  const MushafVerseSeekBar({
    super.key,
    required this.color,
    required this.track,
    required this.text,
    this.steps = false,
  });

  /// The played part and the thumb.
  final Color color;

  /// The part still to play.
  final Color track;

  /// The times and the step buttons.
  final Color text;

  /// Shows the 5-second back / ahead buttons.
  final bool steps;

  @override
  ConsumerState<MushafVerseSeekBar> createState() => _MushafVerseSeekBarState();
}

class _MushafVerseSeekBarState extends ConsumerState<MushafVerseSeekBar> {
  /// Where the finger is while dragging; null otherwise.
  double? _drag;

  String _fmt(Duration d) =>
      '${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:'
      '${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(mushafAudioProvider.notifier);
    final style = context.textStyles.labelSmall?.copyWith(
      color: widget.text,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return StreamBuilder<Duration?>(
      stream: notifier.durationStream,
      builder: (context, total) => StreamBuilder<Duration>(
        stream: notifier.positionStream,
        builder: (context, pos) {
          final t = total.data ?? Duration.zero;
          final ms = t.inMilliseconds.toDouble();
          final played = (pos.data ?? Duration.zero).inMilliseconds
              .toDouble()
              .clamp(0.0, ms == 0 ? 0.0 : ms);
          final value = _drag ?? played;
          final shown = Duration(milliseconds: value.round());

          void step(int seconds) {
            final target = (played + seconds * 1000).clamp(0.0, ms);
            notifier.seek(Duration(milliseconds: target.round()));
          }

          // The bar runs with the reading direction: start on the right.
          final slider = SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3.h,
              activeTrackColor: widget.color,
              inactiveTrackColor: widget.track,
              thumbColor: widget.color,
              overlayColor: widget.color.withValues(alpha: 0.15),
              thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6.r),
              overlayShape: RoundSliderOverlayShape(overlayRadius: 14.r),
              padding: EdgeInsets.symmetric(horizontal: 6.w),
            ),
            child: Slider(
              max: ms == 0 ? 1 : ms,
              value: ms == 0 ? 0 : value.clamp(0, ms),
              onChanged: ms == 0 ? null : (v) => setState(() => _drag = v),
              onChangeEnd: (v) {
                notifier.seek(Duration(milliseconds: v.round()));
                setState(() => _drag = null);
              },
            ),
          );

          return Row(
            children: [
              if (widget.steps)
                _Step(
                  icon: HugeIcons.strokeRoundedGoBackward5Sec,
                  tip: context.l10n.qBack5Seconds,
                  color: widget.text,
                  onTap: () => step(-5),
                ),
              Text(_fmt(shown), style: style),
              Expanded(child: slider),
              Text(_fmt(t), style: style),
              if (widget.steps)
                _Step(
                  icon: HugeIcons.strokeRoundedGoForward5Sec,
                  tip: context.l10n.qForward5Seconds,
                  color: widget.text,
                  onTap: () => step(5),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.icon,
    required this.tip,
    required this.color,
    required this.onTap,
  });

  final AppIconData icon;
  final String tip;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tip,
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
      icon: AppIcon(icon, size: 20.sp, color: color),
    );
  }
}
