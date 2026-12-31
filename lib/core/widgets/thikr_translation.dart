import 'package:flutter/material.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/localization/content_translations.dart';

/// A published translation under a dhikr or hadith, quietly set apart, with
/// the publisher and the grading it gives.
class ThikrTranslation extends StatelessWidget {
  const ThikrTranslation({
    super.key,
    required this.translation,
    required this.fontSize,
  });

  final ContentTranslation translation;

  /// The reading size of the Arabic above; the translation is a little
  /// smaller.
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final source = [
      translation.source,
      if ((translation.grade ?? '').isNotEmpty) translation.grade!,
      if ((translation.attribution ?? '').isNotEmpty) translation.attribution!,
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(color: colors.primary.withValues(alpha: 0.12), height: 1),
        SizedBox(height: context.insets.sm),
        Text(
          translation.text,
          textAlign: TextAlign.start,
          style: context.textStyles.bodyMedium?.copyWith(
            color: colors.textPrimary.withValues(alpha: 0.85),
            fontSize: fontSize * 0.8,
            height: 1.6,
          ),
        ),
        SizedBox(height: context.insets.sm / 2),
        Text(
          context.l10n.translationSource(source),
          style: context.textStyles.labelSmall?.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
