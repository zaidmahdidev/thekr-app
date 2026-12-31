import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/quran_text.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_search_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_quarter_row.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_star_number.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_page_frame.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// A juz in the index. Tapping it goes to its start; the chevron unfolds
/// its hizb quarters (same split as the surah rows: tap = go, button =
/// look inside).
class MushafJuzTile extends StatelessWidget {
  const MushafJuzTile({
    super.key,
    required this.juz,
    required this.quarters,
    required this.palette,
    required this.current,
    required this.currentQuarter,
    required this.expanded,
    required this.onTap,
    required this.onToggle,
    required this.onQuarter,
  });

  final int juz;

  /// First verse of each quarter of this juz, in order.
  final List<MushafAyah> quarters;
  final MushafPalette palette;
  final bool current;

  /// The quarter the reader is in (1..240), to highlight it.
  final int currentQuarter;
  final bool expanded;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final ValueChanged<MushafAyah> onQuarter;

  /// Height of a closed tile including its gap.
  static double get extent => 74.h;
  static double get _gap => 6.h;

  /// Height the open quarters add, for computing scroll offsets.
  static double expandedExtra(int quarterCount) =>
      quarterCount * MushafQuarterRow.extent + 8.h;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.lg);
    final first = quarters.isEmpty ? null : quarters.first;
    final surah = first == null ? null : MushafEngine.surah(first.surah);
    final page = first?.page ?? MushafEngine.startPageOfJuz(juz);
    final subtitle = [
      if (surah != null)
        '${MushafSearchText.surahTitle(surah)} ${QuranText.digits(first!.number)}',
      context.l10n.pageNumber(QuranText.digits(page)),
    ].join('  ·  ');

    return Padding(
      padding: EdgeInsets.only(bottom: _gap),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: current
              ? palette.brand.withValues(alpha: 0.09)
              : expanded
              ? palette.card
              : Colors.transparent,
          borderRadius: radius,
          border: Border.all(
            color: current
                ? palette.brand.withValues(alpha: 0.35)
                : expanded
                ? palette.inkMuted.withValues(alpha: 0.12)
                : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: SizedBox(
                height: extent - _gap - 2,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.insets.sm),
                  child: Row(
                    children: [
                      MushafStarNumber(
                        number: juz,
                        palette: palette,
                        filled: current,
                      ),
                      SizedBox(width: context.insets.sm + 4.w),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mushafJuzName(juz),
                              maxLines: 1,
                              style: context.textStyles.titleSmall?.copyWith(
                                color: current ? palette.brand : palette.ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textStyles.labelSmall?.copyWith(
                                color: palette.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (quarters.isNotEmpty)
                        IconButton(
                          tooltip: expanded ? context.l10n.qHideQuarters : context.l10n.qShowQuarters,
                          onPressed: onToggle,
                          icon: AnimatedRotation(
                            turns: expanded ? 0.5 : 0,
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            child: AppIcon(
                              HugeIcons.strokeRoundedArrowDown01,
                              size: 22.sp,
                              color: expanded
                                  ? palette.brand
                                  : palette.inkMuted,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: expanded
                  ? Padding(
                      padding: EdgeInsets.fromLTRB(
                        context.insets.sm,
                        0,
                        context.insets.sm,
                        8.h,
                      ),
                      child: Column(
                        children: [
                          for (final q in quarters)
                            MushafQuarterRow(
                              key: ValueKey(q.quarter),
                              start: q,
                              palette: palette,
                              current: q.quarter == currentQuarter,
                              onTap: () => onQuarter(q),
                            ),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}
