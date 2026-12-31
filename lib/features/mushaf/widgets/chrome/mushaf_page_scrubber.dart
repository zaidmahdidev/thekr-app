import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Slider over all 604 pages, above the bottom bar.
///
/// While dragging, a bubble shows where the thumb is (surah, page, juz) and
/// the page is only opened on release, so scrubbing stays smooth.
class MushafPageScrubber extends ConsumerStatefulWidget {
  const MushafPageScrubber({super.key, required this.palette});

  final MushafPalette palette;

  @override
  ConsumerState<MushafPageScrubber> createState() => _MushafPageScrubberState();
}

class _MushafPageScrubberState extends ConsumerState<MushafPageScrubber> {
  /// Page under the thumb while dragging, null otherwise.
  int? _dragPage;

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final int page =
        _dragPage ?? ref.watch(mushafReaderProvider.select((s) => s.page));

    // The page bubble floats above the slider while dragging and takes no
    // room otherwise, so the bars above sit right on the slider.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 30.h,
          child: IgnorePointer(
            child: Center(
              child: AnimatedOpacity(
                opacity: _dragPage == null ? 0 : 1,
                duration: const Duration(milliseconds: 120),
                child: _Bubble(page: page, palette: palette),
              ),
            ),
          ),
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3.h,
            activeTrackColor: palette.brand,
            inactiveTrackColor: palette.brand.withValues(alpha: 0.25),
            thumbColor: palette.brand,
            overlayColor: palette.brand.withValues(alpha: 0.12),
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 7.r),
            overlayShape: RoundSliderOverlayShape(overlayRadius: 14.r),
            // Slim: the bar and the player above sit close to it.
            padding: EdgeInsets.symmetric(horizontal: 14.r, vertical: 10.h),
          ),
          child: Slider(
            min: 1,
            max: MushafEngine.pageCount.toDouble(),
            value: page.toDouble(),
            onChanged: (v) {
              final p = v.round();
              if (p != _dragPage) {
                setState(() => _dragPage = p);
              }
            },
            onChangeEnd: (v) {
              final p = v.round();
              setState(() => _dragPage = null);
              mushafGoToPage(ref, p);
            },
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.page, required this.palette});

  final int page;
  final MushafPalette palette;

  @override
  Widget build(BuildContext context) {
    final surah = MushafEngine.surah(MushafEngine.surahOfPage(page));
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.insets.md,
        vertical: 6.h,
      ),
      decoration: BoxDecoration(
        color: palette.brand,
        borderRadius: BorderRadius.circular(context.corners.lg),
        boxShadow: context.shadows.medium,
      ),
      child: Text(
        context.l10n.surahPageJuz(
          surah?.displayName ?? '',
          AppDigits.of(page),
          AppDigits.of(MushafEngine.juzOfPage(page)),
        ),
        style: context.textStyles.labelLarge?.copyWith(
          color: palette.onBrand,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
