import 'package:flutter/material.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/quran_text.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_search_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Live counts of a search: «السور · الآيات · تكرار الكلمة».
class MushafSearchStats extends StatelessWidget {
  const MushafSearchStats({
    super.key,
    required this.outcome,
    required this.palette,
  });

  final MushafSearchOutcome outcome;
  final MushafPalette palette;

  @override
  Widget build(BuildContext context) {
    final base = context.textStyles.labelMedium?.copyWith(
      color: palette.inkMuted,
    );
    final strong = base?.copyWith(
      color: palette.brand,
      fontWeight: FontWeight.w700,
    );

    InlineSpan part(String label, int value) => TextSpan(
      children: [
        TextSpan(text: '$label: '),
        TextSpan(text: QuranText.digits(value), style: strong),
      ],
    );
    const dot = TextSpan(text: '   ·   ');

    return Text.rich(
      TextSpan(
        style: base,
        children: [
          part(context.l10n.qSurahs, outcome.surahCount),
          dot,
          part(context.l10n.qVerses, outcome.hits.length),
          dot,
          part(context.l10n.qOccurrences, outcome.occurrences),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
