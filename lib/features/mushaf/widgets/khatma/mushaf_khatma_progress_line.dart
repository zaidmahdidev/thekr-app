import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_khatma_planner.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_khatma_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';

/// A hair-thin line across the top of the reader while the page on screen
/// is in today's portion of a khatma: how much of the portion is read.
/// Nothing at all otherwise, so the page stays clean.
class MushafKhatmaProgressLine extends ConsumerWidget {
  const MushafKhatmaProgressLine({super.key, required this.palette});

  final MushafPalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(mushafReaderProvider.select((s) => s.page));
    final khatmas = ref.watch(mushafKhatmaProvider);
    final k = khatmas.where((k) {
      final t = k.today;
      return !k.finished &&
          t != null &&
          page >= t.fromPage &&
          page <= t.toPage &&
          !MushafKhatmaPlanner.todayDone(k);
    }).firstOrNull;

    final value = k == null
        ? 0.0
        : MushafKhatmaPlanner.todayRead(k) / k.today!.pageCount;
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: k == null ? 0 : 1,
        duration: const Duration(milliseconds: 300),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: value),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => LinearProgressIndicator(
            value: v,
            minHeight: 2.5.h,
            color: palette.brand,
            backgroundColor: palette.brand.withValues(alpha: 0.12),
          ),
        ),
      ),
    );
  }
}
