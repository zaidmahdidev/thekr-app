import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_tajweed_rule.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_word_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// What each tajweed colour of the Mushaf means. Eight small colour chips;
/// the chosen one shows a real word from the Mushaf, in its own glyphs and
/// colours, with one line on the rule. Seeing the colour on the letter
/// teaches it faster than reading about it.
Future<void> showMushafTajweedGuide(BuildContext context) {
  return showMushafModal<void>(context, builder: (_) => const _Guide());
}

class _Guide extends ConsumerStatefulWidget {
  const _Guide();

  @override
  ConsumerState<_Guide> createState() => _GuideState();
}

class _GuideState extends ConsumerState<_Guide> {
  final _rules = MushafEngine.tajweedGuide();
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final rule = _rules[_selected];

    return MushafSheet(
      title: context.l10n.qTajweedColoursGuide,
      subtitle: context.l10n.qChooseAColourToSee,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final gap = context.insets.sm;
              final width = (box.maxWidth - gap * 3) / 4;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var i = 0; i < _rules.length; i++)
                    SizedBox(
                      width: width,
                      child: _Chip(
                        rule: _rules[i],
                        palette: palette,
                        selected: i == _selected,
                        onTap: () => setState(() => _selected = i),
                      ),
                    ),
                ],
              );
            },
          ),
          SizedBox(height: context.insets.md),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _Example(
              key: ValueKey(_selected),
              rule: rule,
              palette: palette,
            ),
          ),
          SizedBox(height: context.insets.sm),
          Text(
            context.l10n.qTheColoursHelpWithReading,
            textAlign: TextAlign.center,
            style: context.textStyles.labelSmall?.copyWith(
              color: palette.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// A colour and its short name; tinted with its colour when chosen.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.rule,
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final MushafTajweedRule rule;
  final MushafPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.lg);
    return Semantics(
      button: true,
      selected: selected,
      label: rule.title,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(vertical: 9.h, horizontal: 4.w),
          decoration: BoxDecoration(
            color: selected ? rule.color.withValues(alpha: 0.14) : palette.card,
            borderRadius: radius,
            border: Border.all(
              color: selected ? rule.color : Colors.transparent,
              width: 1.4,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 14.w,
                height: 14.w,
                decoration: BoxDecoration(
                  color: rule.color,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(height: 5.h),
              // Shrinks a long name to fit rather than cutting it.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  rule.short,
                  maxLines: 1,
                  style: context.textStyles.labelSmall?.copyWith(
                    color: palette.ink,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The chosen rule: its example words as printed in the Mushaf (always in
/// tajweed colours here, even when colouring is off for reading), its name
/// and one line about it.
class _Example extends ConsumerWidget {
  const _Example({super.key, required this.rule, required this.palette});

  final MushafTajweedRule rule;
  final MushafPalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = rule.example;
    final ayah = MushafEngine.ayahOf(e.surah, e.ayah);
    final words = ayah == null
        ? null
        : ref.watch(mushafSheetWordsProvider(ayah)).valueOrNull;
    final shown = [
      for (final w in words ?? const [])
        if (w.word.number >= e.from && w.word.number <= e.to) w,
    ];
    final surah = MushafEngine.surah(e.surah);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.insets.md),
      decoration: BoxDecoration(
        color: palette.page,
        borderRadius: BorderRadius.circular(context.corners.lg),
        border: Border.all(color: rule.color.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 64.h,
            child: Center(
              child: shown.isEmpty
                  ? SizedBox.square(
                      dimension: 18.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: palette.brand,
                      ),
                    )
                  : Text.rich(
                      TextSpan(
                        children: [
                          for (final w in shown)
                            TextSpan(
                              text: w.word.glyphs,
                              style: TextStyle(
                                fontFamily: MushafEngine.fontFamily(
                                  w.page,
                                  dark: palette.isDark,
                                  tajweed: true,
                                ),
                              ),
                            ),
                        ],
                      ),
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 36.sp,
                        height: 1.6,
                        color: palette.ink,
                      ),
                    ),
            ),
          ),
          Text(
            rule.title,
            textAlign: TextAlign.center,
            style: context.textStyles.titleSmall?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            rule.hint,
            textAlign: TextAlign.center,
            style: context.textStyles.bodySmall?.copyWith(
              color: palette.inkMuted,
              height: 1.5,
            ),
          ),
          if (surah != null) ...[
            SizedBox(height: 4.h),
            Text(
              '${surah.plainName}: ${AppDigits.of(e.ayah)}',
              style: context.textStyles.labelSmall?.copyWith(
                color: palette.inkMuted.withValues(alpha: 0.7),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
