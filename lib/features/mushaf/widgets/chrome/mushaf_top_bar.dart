import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_bar_button.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Top bar of the reader (shown with a tap on the page): getting around.
///
/// From the start side: back, index — where the reader is (surah, page,
/// juz; a tap opens the index) — search, bookmarks. Reading tools live in
/// the bottom bar, under the thumb.
class MushafTopBar extends ConsumerWidget {
  const MushafTopBar({
    super.key,
    required this.palette,
    required this.onBack,
    required this.onIndex,
    required this.onSearch,
    required this.onBookmarks,
  });

  final MushafPalette palette;
  final VoidCallback onBack;
  final VoidCallback onIndex;
  final VoidCallback onSearch;
  final VoidCallback onBookmarks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(mushafReaderProvider.select((s) => s.page));
    final surah = MushafEngine.surah(MushafEngine.surahOfPage(page));

    return Material(
      color: palette.brand,
      borderRadius: BorderRadius.vertical(
        bottom: Radius.circular(context.corners.xl),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Row(
            children: [
              // AppIcon mirrors this arrow in RTL: it is drawn pointing
              // right, the way back in Arabic.
              MushafBarButton(
                icon: HugeIcons.strokeRoundedArrowLeft01,
                tooltip: context.l10n.qBack,
                color: palette.onBrand,
                onTap: onBack,
              ),
              MushafBarButton(
                icon: HugeIcons.strokeRoundedMenu01,
                tooltip: context.l10n.qIndex,
                color: palette.onBrand,
                onTap: onIndex,
              ),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(context.corners.md),
                  onTap: onIndex,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          surah == null ? '' : context.l10n.surahTitle(surah.displayName),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textStyles.titleSmall?.copyWith(
                            color: palette.onBrand,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          context.l10n.pageJuz(
                            AppDigits.of(page),
                            AppDigits.of(MushafEngine.juzOfPage(page)),
                          ),
                          maxLines: 1,
                          style: context.textStyles.labelSmall?.copyWith(
                            color: palette.onBrand.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              MushafBarButton(
                icon: HugeIcons.strokeRoundedSearch01,
                tooltip: context.l10n.qSearch,
                color: palette.onBrand,
                onTap: onSearch,
              ),
              MushafBarButton(
                icon: HugeIcons.strokeRoundedBookmark02,
                tooltip: context.l10n.qBookmarks,
                color: palette.onBrand,
                onTap: onBookmarks,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
