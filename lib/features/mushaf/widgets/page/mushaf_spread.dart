import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_page.dart';

/// Two facing pages, as in an open Mushaf: the odd page on the right, the
/// even one on the left, with a soft shadow along the spine.
class MushafSpread extends ConsumerWidget {
  const MushafSpread({
    super.key,
    required this.rightPage,
    required this.onSelectionDone,
  });

  /// The odd page (1, 3, 5…); the next page faces it.
  final int rightPage;
  final VoidCallback onSelectionDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final leftPage = rightPage + 1;
    final shade = palette.ink.withValues(alpha: palette.isDark ? 0.35 : 0.12);

    // Laid out left to right so "right" and "left" are the physical sides.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        children: [
          Expanded(
            child: leftPage <= MushafEngine.pageCount
                ? Directionality(
                    textDirection: TextDirection.rtl,
                    child: MushafPage(
                      page: leftPage,
                      wholePage: true,
                      onSelectionDone: onSelectionDone,
                    ),
                  )
                : ColoredBox(color: palette.page),
          ),
          // The spine: the paper darkens slightly toward the fold.
          Container(
            width: 14.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [palette.page, shade, palette.page],
              ),
            ),
          ),
          Expanded(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: MushafPage(
                page: rightPage,
                wholePage: true,
                onSelectionDone: onSelectionDone,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
