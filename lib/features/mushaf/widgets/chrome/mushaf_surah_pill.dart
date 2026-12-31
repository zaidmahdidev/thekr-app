import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Small floating label at the top in list mode: the surah and juz the
/// reader is in, updated while scrolling.
class MushafSurahPill extends ConsumerWidget {
  const MushafSurahPill({super.key, required this.palette});

  final MushafPalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(mushafReaderProvider.select((s) => s.page));
    final surah = MushafEngine.surah(MushafEngine.surahOfPage(page));
    if (surah == null) return const SizedBox.shrink();

    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        child: IgnorePointer(
          child: Container(
            margin: EdgeInsets.only(top: 4.h),
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: palette.surface.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(context.corners.xl),
              boxShadow: context.shadows.low,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                context.l10n.surahJuz(
                  surah.displayName,
                  AppDigits.of(MushafEngine.juzOfPage(page)),
                ),
                key: ValueKey(surah.number),
                style: context.textStyles.labelMedium?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
