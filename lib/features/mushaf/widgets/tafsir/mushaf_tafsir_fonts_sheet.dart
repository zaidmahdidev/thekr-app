import 'package:flutter/material.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tafsir_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Text sizes of the tafsir reader, each with a live preview.
Future<void> showMushafTafsirFonts(BuildContext context) {
  return showMushafModal<void>(context, builder: (_) => const _FontsSheet());
}

class _FontsSheet extends ConsumerWidget {
  const _FontsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final fonts = ref.watch(mushafTafsirFontsProvider);
    final notifier = ref.read(mushafTafsirFontsProvider.notifier);

    return MushafSheet(
      title: context.l10n.fontSize,
      actions: [
        TextButton(
          onPressed: notifier.reset,
          child: Text(
            context.l10n.commonDefault,
            style: context.textStyles.labelLarge?.copyWith(
              color: palette.brand,
            ),
          ),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SizeRow(
            palette: palette,
            title: context.l10n.qQuranText,
            value: fonts.quran,
            min: 18,
            max: 44,
            onChanged: notifier.setQuran,
            preview: Text(
              'ٱلۡحَمۡدُ لِلَّهِ رَبِّ ٱلۡعَٰلَمِينَ',
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: MushafAssets.hafsFont,
                package: MushafAssets.package,
                fontSize: fonts.quran.sp,
                height: 1.8,
                color: palette.ink,
              ),
            ),
          ),
          SizedBox(height: context.insets.md),
          _SizeRow(
            palette: palette,
            title: context.l10n.qTafsirText,
            value: fonts.tafsir,
            min: 13,
            max: 30,
            onChanged: notifier.setTafsir,
            preview: Text(
              'الحمد: الثناء على الله بصفات الكمال.',
              textAlign: TextAlign.center,
              style: context.textStyles.bodyLarge?.copyWith(
                color: palette.ink,
                fontSize: fonts.tafsir.sp,
                height: 1.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SizeRow extends StatelessWidget {
  const _SizeRow({
    required this.palette,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.preview,
  });

  final MushafPalette palette;
  final String title;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final Widget preview;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.insets.md),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: context.textStyles.labelLarge?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                AppDigits.of(value.round()),
                style: context.textStyles.labelLarge?.copyWith(
                  color: palette.brand,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: palette.brand,
              inactiveTrackColor: palette.brand.withValues(alpha: 0.2),
              thumbColor: palette.brand,
              overlayColor: palette.brand.withValues(alpha: 0.12),
            ),
            child: Slider(
              min: min,
              max: max,
              divisions: (max - min).round(),
              value: value.clamp(min, max),
              onChanged: onChanged,
            ),
          ),
          SizedBox(height: 4.h),
          preview,
        ],
      ),
    );
  }
}
