import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// What the big round button of the tasmee bar does now.
enum MushafRecordButtonKind {
  /// Start reciting.
  record,

  /// Stop (the microphone is open, or teacher mode is running).
  stop,

  /// Waiting (preparing the engine, judging the recitation).
  busy,

  /// Download the offline model first.
  download,

  /// The model is downloading.
  downloading,
}

/// The big round button of the tasmee bar. A soft ring pulses around it
/// while the microphone listens; it turns into a spinner while waiting and
/// into a download button (with its progress) before the first test.
class MushafTasmeeRecordButton extends StatefulWidget {
  const MushafTasmeeRecordButton({
    super.key,
    required this.palette,
    required this.kind,
    required this.onTap,
    this.listening = false,
    this.progress = 0,
  });

  final MushafPalette palette;
  final MushafRecordButtonKind kind;
  final VoidCallback onTap;

  /// The microphone is open (the ring pulses).
  final bool listening;

  /// Download progress, 0..1.
  final double progress;

  @override
  State<MushafTasmeeRecordButton> createState() =>
      _MushafTasmeeRecordButtonState();
}

class _MushafTasmeeRecordButtonState extends State<MushafTasmeeRecordButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant MushafTasmeeRecordButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listening != widget.listening) _syncPulse();
  }

  void _syncPulse() {
    if (widget.listening) {
      _pulse.repeat();
    } else {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  String get _tooltip => switch (widget.kind) {
    MushafRecordButtonKind.record => context.l10n.qStartReciting,
    MushafRecordButtonKind.stop => context.l10n.commonStop,
    MushafRecordButtonKind.busy => context.l10n.qPleaseWait,
    MushafRecordButtonKind.download => context.l10n.qDownloadTheRecitationModel,
    MushafRecordButtonKind.downloading => context.l10n.qDownloading,
  };

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final size = 48.w;
    final stopColor = p.mistake.withValues(alpha: 1);

    final Widget face = switch (widget.kind) {
      MushafRecordButtonKind.record => AppIcon(
        HugeIcons.strokeRoundedMic01,
        key: const ValueKey('record'),
        size: 26.sp,
        color: p.brand,
      ),
      MushafRecordButtonKind.stop => AppIcon(
        HugeIcons.strokeRoundedStop,
        key: const ValueKey('stop'),
        size: 26.sp,
        color: stopColor,
      ),
      MushafRecordButtonKind.busy => SizedBox(
        key: const ValueKey('busy'),
        width: 22.w,
        height: 22.w,
        child: CircularProgressIndicator(strokeWidth: 2.4, color: p.brand),
      ),
      MushafRecordButtonKind.download => AppIcon(
        HugeIcons.strokeRoundedDownload04,
        key: const ValueKey('download'),
        size: 24.sp,
        color: p.brand,
      ),
      MushafRecordButtonKind.downloading => Stack(
        key: const ValueKey('downloading'),
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 34.w,
            height: 34.w,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: widget.progress),
              duration: const Duration(milliseconds: 300),
              builder: (_, v, _) => CircularProgressIndicator(
                value: v <= 0 ? null : v,
                strokeWidth: 2.6,
                color: p.brand,
                backgroundColor: p.brand.withValues(alpha: 0.15),
              ),
            ),
          ),
          AppIcon(
            HugeIcons.strokeRoundedDownload04,
            size: 16.sp,
            color: p.brand,
          ),
        ],
      ),
    };

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (_, _) {
              if (!widget.listening) return const SizedBox.shrink();
              final t = Curves.easeOut.transform(_pulse.value);
              return Transform.scale(
                scale: 1 + 0.45 * t,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.onBrand.withValues(alpha: 0.35 * (1 - t)),
                  ),
                ),
              );
            },
          ),
          Tooltip(
            message: _tooltip,
            child: Material(
              color: p.onBrand,
              shape: const CircleBorder(),
              elevation: 2,
              shadowColor: p.ink.withValues(alpha: 0.3),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap:
                    widget.kind == MushafRecordButtonKind.busy ||
                        widget.kind == MushafRecordButtonKind.downloading
                    ? null
                    : widget.onTap,
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, a) => ScaleTransition(
                        scale: Tween(begin: 0.7, end: 1.0).animate(a),
                        child: FadeTransition(opacity: a, child: child),
                      ),
                      child: face,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
