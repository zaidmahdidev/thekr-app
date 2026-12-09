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
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_player_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_reciter_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_verse_popup.dart';

/// Floating player at the bottom of the reader while a recitation runs.
/// Everything is changed right here, while it plays: the verse (chip on
/// the right), the reciter (centre), the speed (chip on the left), the
/// verse repeat, and the transport. A thin line follows the verse. The
/// blank areas open the full player for the passage and its repeats.
/// It stays visible when the bars are hidden.
class MushafMiniPlayer extends ConsumerWidget {
  const MushafMiniPlayer({
    super.key,
    required this.palette,
    this.withSafeArea = true,
  });

  final MushafPalette palette;

  /// Pad for the system bar under it (false when the bottom bar is below).
  final bool withSafeArea;

  /// Distance from the card's top edge to the foot of the safe area, so
  /// the verse popup rises just above the card wherever it sits (over the
  /// bottom bar, the auto-scroll bar…).
  static double _spaceBelowTop(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    final media = MediaQuery.of(context);
    if (box == null || !box.hasSize) return 200;
    final top = box.localToGlobal(Offset.zero).dy;
    return media.size.height - media.padding.bottom - top + 8;
  }

  static const _speeds = [0.75, 1.0, 1.25, 1.5, 2.0];
  static const _repeats = [1, 2, 3, 5, 10];

  static String _speedLabel(double s) =>
      '×${s.toString().replaceAll(RegExp(r'\.0$'), '')}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(mushafAudioProvider);
    final notifier = ref.read(mushafAudioProvider.notifier);
    final plan = audio.plan;
    if (plan == null) return const SizedBox.shrink();

    final uq = audio.currentUq ?? plan.fromUq;
    final ayah = MushafEngine.ayah(uq);
    final surah = ayah == null ? null : MushafEngine.surah(ayah.surah);
    final on = palette.onBrand;
    final bottom = withSafeArea
        ? context.insets.sm + MediaQuery.paddingOf(context).bottom
        : 4.h;

    Future<void> pickVerse() async {
      final picked = await showMushafVersePopup(
        context,
        palette: palette,
        currentUq: uq,
        bottomOffset: _spaceBelowTop(context),
        fromUq: plan.fromUq,
        toUq: plan.toUq,
      );
      if (picked != null) await notifier.goTo(picked);
    }

    Future<void> pickReciter() async {
      final picked = await showMushafReciters(context);
      if (picked != null) await notifier.setReciter(picked);
    }

    void cycleRepeat() {
      final i = _repeats.indexOf(plan.ayahRepeat);
      notifier.setRepeats(
        ayahRepeat: _repeats[(i < 0 ? 0 : i + 1) % _repeats.length],
      );
    }

    Widget icon(
      AppIconData data,
      String tip,
      VoidCallback onTap, {
      double? size,
      Color? color,
      bool enabled = true,
    }) {
      return IconButton(
        tooltip: tip,
        visualDensity: VisualDensity.compact,
        onPressed: enabled ? onTap : null,
        icon: AppIcon(
          data,
          size: size ?? 22.sp,
          color: enabled ? color ?? on : on.withValues(alpha: 0.35),
        ),
      );
    }

    final top = Row(
      children: [
        _Chip(
          palette: palette,
          label: surah == null || ayah == null
              ? '…'
              : '${surah.plainName}: ${AppDigits.of(ayah.number)}',
          tip: 'اختيار الآية',
          onTap: pickVerse,
        ),
        Expanded(
          child: InkWell(
            onTap: pickReciter,
            borderRadius: BorderRadius.circular(context.corners.md),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      audio.reciter.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.labelLarge?.copyWith(
                        color: on,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: 2.w),
                  AppIcon(
                    HugeIcons.strokeRoundedArrowDown01,
                    size: 14.sp,
                    color: on.withValues(alpha: 0.8),
                  ),
                ],
              ),
            ),
          ),
        ),
        PopupMenuButton<double>(
          tooltip: 'السرعة',
          initialValue: audio.speed,
          color: palette.surface,
          position: PopupMenuPosition.over,
          // Opens above the card instead of over its controls.
          offset: Offset(0, -(_speeds.length * 40.h + 20.h)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.corners.lg),
          ),
          onSelected: notifier.setSpeed,
          itemBuilder: (context) => [
            for (final s in _speeds)
              PopupMenuItem(
                value: s,
                height: 40.h,
                child: Text(
                  _speedLabel(s),
                  style: context.textStyles.titleSmall?.copyWith(
                    color: s == audio.speed ? palette.brand : palette.ink,
                    fontWeight: s == audio.speed
                        ? FontWeight.bold
                        : FontWeight.w500,
                  ),
                ),
              ),
          ],
          child: _Chip(palette: palette, label: _speedLabel(audio.speed)),
        ),
      ],
    );

    final transport = Row(
      children: [
        // Verse repeat: how many times each verse is recited, always
        // shown (×١ = once). Each tap steps 1 → 2 → 3 → 5 → 10 → 1.
        Tooltip(
          message: 'تكرار كل آية',
          child: InkWell(
            onTap: cycleRepeat,
            borderRadius: BorderRadius.circular(context.corners.xl),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: plan.ayahRepeat > 1
                    ? palette.accent.withValues(alpha: 0.22)
                    : null,
                borderRadius: BorderRadius.circular(context.corners.xl),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIcon(
                    HugeIcons.strokeRoundedRepeatOne01,
                    size: 20.sp,
                    color: plan.ayahRepeat > 1
                        ? palette.accent
                        : on.withValues(alpha: 0.75),
                  ),
                  SizedBox(width: 3.w),
                  Text(
                    plan.ayahRepeat > 1
                        ? '${AppDigits.of(audio.ayahPass)}/${AppDigits.of(plan.ayahRepeat)}'
                        : AppDigits.of(1),
                    style: context.textStyles.labelMedium?.copyWith(
                      color: plan.ayahRepeat > 1
                          ? palette.accent
                          : on.withValues(alpha: 0.75),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Spacer(),
        // Reading runs right to left: the previous verse is on the right
        // (arrow pointing right), the next one on the left; each is dimmed
        // at its end of the passage.
        icon(
          HugeIcons.strokeRoundedNext,
          'الآية السابقة',
          notifier.previous,
          enabled: uq > plan.fromUq,
        ),
        SizedBox(width: 6.w),
        // Play / pause: a light disc, the one strong element of the card.
        Semantics(
          button: true,
          label: audio.playing ? 'إيقاف مؤقت' : 'تشغيل',
          child: InkResponse(
            onTap: notifier.togglePause,
            radius: 28.w,
            child: Container(
              width: 46.w,
              height: 46.w,
              decoration: BoxDecoration(color: on, shape: BoxShape.circle),
              child: Center(
                child: audio.loading
                    ? SizedBox.square(
                        dimension: 20.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: palette.brand,
                        ),
                      )
                    : AppIcon(
                        audio.playing
                            ? HugeIcons.strokeRoundedPause
                            : HugeIcons.strokeRoundedPlay,
                        size: 24.sp,
                        color: palette.brand,
                      ),
              ),
            ),
          ),
        ),
        SizedBox(width: 6.w),
        icon(
          HugeIcons.strokeRoundedPrevious,
          'الآية التالية',
          notifier.next,
          enabled: uq < plan.toUq,
        ),
        const Spacer(),
        icon(
          HugeIcons.strokeRoundedStop,
          'إنهاء',
          notifier.stop,
          color: on.withValues(alpha: 0.75),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.insets.md,
        0,
        context.insets.md,
        bottom,
      ),
      child: Material(
        color: palette.brand,
        elevation: 6,
        shadowColor: palette.ink.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(context.corners.xl),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showMushafPlayer(context),
          child: Padding(
            padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 2.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                top,
                SizedBox(height: 6.h),
                _VerseLine(palette: palette),
                transport,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small light pill on the player (verse, speed); a dropdown hint when it
/// opens a choice.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.palette,
    required this.label,
    this.tip,
    this.onTap,
  });

  final MushafPalette palette;
  final String label;
  final String? tip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final on = palette.onBrand;
    final pill = Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: on.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(context.corners.xl),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: context.textStyles.labelMedium?.copyWith(
              color: on,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (onTap != null) ...[
            SizedBox(width: 3.w),
            AppIcon(
              HugeIcons.strokeRoundedArrowDown01,
              size: 13.sp,
              color: on.withValues(alpha: 0.8),
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return pill;
    return Tooltip(
      message: tip ?? label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.corners.xl),
        child: pill,
      ),
    );
  }
}

/// Thin line following the current verse, with its elapsed / total time.
class _VerseLine extends ConsumerWidget {
  const _VerseLine({required this.palette});

  final MushafPalette palette;

  String _fmt(Duration d) =>
      '${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:'
      '${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(mushafAudioProvider.notifier);
    final style = context.textStyles.labelSmall?.copyWith(
      color: palette.onBrand.withValues(alpha: 0.75),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return StreamBuilder<Duration?>(
      stream: notifier.durationStream,
      builder: (context, total) => StreamBuilder<Duration>(
        stream: notifier.positionStream,
        builder: (context, pos) {
          final t = total.data ?? Duration.zero;
          final p = pos.data ?? Duration.zero;
          final value = t.inMilliseconds == 0
              ? 0.0
              : (p.inMilliseconds / t.inMilliseconds).clamp(0.0, 1.0);
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: Row(
              children: [
                Text(_fmt(p), style: style),
                SizedBox(width: context.insets.sm),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(context.corners.sm),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 3.h,
                      color: palette.accent,
                      backgroundColor: palette.onBrand.withValues(alpha: 0.2),
                    ),
                  ),
                ),
                SizedBox(width: context.insets.sm),
                Text(_fmt(t), style: style),
              ],
            ),
          );
        },
      ),
    );
  }
}
