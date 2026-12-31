import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/quran_text.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_search_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_ayah_number_badge.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// A verse the search found: number, surah and page on top, and the verse
/// with every match highlighted. Long verses are cut around the first match
/// so the match is always on screen.
class MushafSearchResultCard extends StatelessWidget {
  const MushafSearchResultCard({
    super.key,
    required this.hit,
    required this.palette,
    required this.onTap,
  });

  final MushafSearchHit hit;
  final MushafPalette palette;
  final VoidCallback onTap;

  /// Verses longer than this are shown as an excerpt.
  static const int _maxChars = 240;

  /// Characters kept before the first match in an excerpt.
  static const int _lead = 80;

  @override
  Widget build(BuildContext context) {
    final surah = MushafEngine.surah(hit.surah);
    final title = surah == null ? '' : MushafSearchText.surahTitle(surah);
    final radius = BorderRadius.circular(context.corners.lg);

    return Padding(
      padding: EdgeInsets.only(bottom: context.insets.sm),
      child: Material(
        color: palette.card,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              context.insets.md,
              context.insets.sm + 4.h,
              context.insets.md,
              context.insets.sm + 4.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    MushafAyahNumberBadge(number: hit.number, palette: palette),
                    SizedBox(width: context.insets.sm),
                    Expanded(
                      child: Text(
                        context.l10n.surahTitle(title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.labelLarge?.copyWith(
                          color: palette.brand,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      context.l10n.pageNumber(QuranText.digits(hit.page)),
                      style: context.textStyles.labelSmall?.copyWith(
                        color: palette.inkMuted,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Text.rich(
                  TextSpan(children: _spans()),
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: MushafAssets.hafsFont,
                    package: MushafAssets.package,
                    fontSize: 18.sp,
                    height: 1.85,
                    color: palette.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The verse (or an excerpt around the first match) split into plain and
  /// highlighted runs.
  List<InlineSpan> _spans() {
    final text = hit.text;
    final ranges = hit.ranges;
    var from = 0;
    var to = text.length;
    if (text.length > _maxChars && ranges.isNotEmpty) {
      final first = ranges.first;
      if (first > _lead) {
        final cut = text.lastIndexOf(' ', first - _lead);
        from = cut < 0 ? 0 : cut + 1;
      }
      if (to - from > _maxChars) {
        final cut = text.indexOf(' ', from + _maxChars);
        to = cut < 0 ? text.length : cut;
        // Never cut away the first match itself.
        if (to < ranges[1]) to = text.length;
      }
    }

    final mark = TextStyle(
      backgroundColor: palette.accent.withValues(alpha: 0.38),
      color: palette.ink,
    );
    final spans = <InlineSpan>[];
    if (from > 0) spans.add(const TextSpan(text: '… '));
    var cursor = from;
    for (var i = 0; i + 1 < ranges.length; i += 2) {
      final start = ranges[i].clamp(cursor, to);
      final end = ranges[i + 1].clamp(from, to);
      if (end <= start) continue;
      if (start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, start)));
      }
      spans.add(TextSpan(text: text.substring(start, end), style: mark));
      cursor = end;
    }
    if (cursor < to) spans.add(TextSpan(text: text.substring(cursor, to)));
    if (to < text.length) spans.add(const TextSpan(text: ' …'));
    return spans;
  }
}
