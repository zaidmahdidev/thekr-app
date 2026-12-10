import 'package:flutter/material.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_downloads_tile.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_switch.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/settings/mushaf_tajweed_guide_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/settings/mushaf_theme_card.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_zoom_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_confirm_dialog.dart';

/// Reading settings. Every change applies at once to the page behind the
/// sheet (the sheet itself recolours too), so the user sees the result
/// while choosing.
Future<void> showMushafSettings(BuildContext context) {
  return showMushafModal<void>(context, builder: (_) => const _SettingsSheet());
}

class _SettingsSheet extends ConsumerWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final settings = ref.watch(mushafSettingsProvider);
    final notifier = ref.read(mushafSettingsProvider.notifier);
    final scale = ref.watch(mushafTextScaleProvider);

    Widget section(String title) => Padding(
      padding: EdgeInsets.only(top: context.insets.md, bottom: 6.h),
      child: Text(
        title,
        style: context.textStyles.labelLarge?.copyWith(
          color: palette.inkMuted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return MushafSheet(
      title: 'إعدادات القراءة',
      child: DefaultTextStyle.merge(
        style: TextStyle(color: palette.ink),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            section('المظهر'),
            Row(
              children: [
                for (final t in MushafTheme.values) ...[
                  if (t != MushafTheme.values.first)
                    SizedBox(width: context.insets.sm),
                  Expanded(
                    child: MushafThemeCard(
                      theme: t,
                      selected: settings.theme == t,
                      onTap: () => notifier.setTheme(t),
                    ),
                  ),
                ],
              ],
            ),
            section('القراءة'),
            _Toggle(
              palette: palette,
              icon: HugeIcons.strokeRoundedPaintBrush02,
              title: 'تلوين التجويد',
              subtitle: 'تلوين الحروف حسب أحكام التجويد',
              value: settings.tajweed,
              onChanged: notifier.setTajweed,
            ),
            _Link(
              palette: palette,
              icon: HugeIcons.strokeRoundedColors,
              title: 'ألوان التجويد',
              subtitle: 'تعرّف على معنى كل لون',
              onTap: () => showMushafTajweedGuide(context),
            ),
            _Card(
              palette: palette,
              child: Row(
                children: [
                  AppIcon(
                    HugeIcons.strokeRoundedArrowDataTransferVertical,
                    size: 22.sp,
                    color: palette.brand,
                  ),
                  SizedBox(width: context.insets.md),
                  Text(
                    'تقليب الصفحات',
                    style: context.textStyles.titleSmall?.copyWith(
                      color: palette.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  SegmentedButton<MushafPageFlow>(
                    segments: [
                      for (final f in MushafPageFlow.values)
                        ButtonSegment(value: f, label: Text(f.title)),
                    ],
                    selected: {settings.pageFlow},
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      foregroundColor: palette.ink,
                      selectedForegroundColor: palette.onBrand,
                      selectedBackgroundColor: palette.brand,
                      side: BorderSide(
                        color: palette.brand.withValues(alpha: 0.4),
                      ),
                    ),
                    onSelectionChanged: (s) => notifier.setPageFlow(s.first),
                  ),
                ],
              ),
            ),
            // The pages' text size, set by pinching with two fingers.
            _Card(
              palette: palette,
              child: Row(
                children: [
                  AppIcon(
                    HugeIcons.strokeRoundedTextFont,
                    size: 22.sp,
                    color: palette.brand,
                  ),
                  SizedBox(width: context.insets.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'حجم خط الصفحات',
                          style: context.textStyles.titleSmall?.copyWith(
                            color: palette.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          scale <= 1
                              ? 'حجم الصفحة · كبّره بإصبعين على الصفحة'
                              : '${AppDigits.of((scale * 100).round())}٪ · غيّره بإصبعين على الصفحة',
                          style: context.textStyles.labelSmall?.copyWith(
                            color: palette.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (scale > 1)
                    TextButton(
                      onPressed: () =>
                          ref.read(mushafTextScaleProvider.notifier).reset(),
                      child: Text(
                        'الافتراضي',
                        style: context.textStyles.labelLarge?.copyWith(
                          color: palette.brand,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            _Toggle(
              palette: palette,
              icon: HugeIcons.strokeRoundedSun03,
              title: 'إبقاء الشاشة مضاءة',
              subtitle: 'لا تنطفئ الشاشة أثناء القراءة',
              value: settings.keepAwake,
              onChanged: notifier.setKeepAwake,
            ),
            section('التلاوات'),
            MushafDownloadsTile(palette: palette),
            SizedBox(height: context.insets.md),
            Center(
              child: TextButton.icon(
                onPressed: () async {
                  final ok = await showMushafConfirm(
                    context,
                    title: 'استعادة الإعدادات الافتراضية؟',
                    message:
                        'تعود الألوان والتجويد وحجم الخط وتقليب الصفحات '
                        'كما كانت أول مرة. علاماتك وملاحظاتك وختماتك لا تتغير.',
                    confirmLabel: 'استعادة',
                  );
                  if (!ok) return;
                  notifier.reset();
                  ref.read(mushafTextScaleProvider.notifier).reset();
                },
                icon: AppIcon(
                  HugeIcons.strokeRoundedRefresh,
                  size: 18.sp,
                  color: palette.inkMuted,
                ),
                label: Text(
                  'استعادة الإعدادات الافتراضية',
                  style: context.textStyles.labelLarge?.copyWith(
                    color: palette.inkMuted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.palette,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final MushafPalette palette;
  final AppIconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.insets.sm),
      child: Material(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(context.corners.lg),
          onTap: () {
            onChanged(!value);
          },
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.insets.md,
              vertical: 8.h,
            ),
            child: Row(
              children: [
                AppIcon(icon, size: 22.sp, color: palette.brand),
                SizedBox(width: context.insets.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: context.textStyles.titleSmall?.copyWith(
                          color: palette.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: context.textStyles.labelSmall?.copyWith(
                          color: palette.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                MushafSwitch(value: value, onChanged: onChanged),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A row of the settings that opens a page (same look as [_Toggle]).
class _Link extends StatelessWidget {
  const _Link({
    required this.palette,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final MushafPalette palette;
  final AppIconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.insets.sm),
      child: Material(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(context.corners.lg),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.insets.md,
              vertical: 12.h,
            ),
            child: Row(
              children: [
                AppIcon(icon, size: 22.sp, color: palette.brand),
                SizedBox(width: context.insets.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: context.textStyles.titleSmall?.copyWith(
                          color: palette.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: context.textStyles.labelSmall?.copyWith(
                          color: palette.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                // Drawn pointing right; AppIcon mirrors it in RTL, so it
                // points left, toward where reading goes (as the downloads
                // row does).
                AppIcon(
                  HugeIcons.strokeRoundedArrowRight01,
                  size: 18.sp,
                  color: palette.inkMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A settings row's card, as the switches and links have.
class _Card extends StatelessWidget {
  const _Card({required this.palette, required this.child});

  final MushafPalette palette;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: context.insets.sm),
      padding: EdgeInsets.symmetric(
        horizontal: context.insets.md,
        vertical: 8.h,
      ),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.lg),
      ),
      child: child,
    );
  }
}
