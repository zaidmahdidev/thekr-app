import 'package:flutter/material.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';

/// About a surah (opened from its banner): swipe sideways for the surahs
/// before and after it.
Future<void> showMushafSurahInfo(BuildContext context, int surah) {
  return showMushafModal<void>(
    context,
    builder: (_) => _SurahInfoSheet(surah: surah),
  );
}

class _SurahInfoSheet extends ConsumerStatefulWidget {
  const _SurahInfoSheet({required this.surah});

  final int surah;

  @override
  ConsumerState<_SurahInfoSheet> createState() => _SurahInfoSheetState();
}

class _SurahInfoSheetState extends ConsumerState<_SurahInfoSheet> {
  late final PageController _controller = PageController(
    initialPage: widget.surah - 1,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);

    return MushafSheet(
      fill: true,
      padded: false,
      title: 'معلومات السورة',
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: MushafEngine.surahCount,
              itemBuilder: (context, i) =>
                  _SurahPage(surah: i + 1, palette: palette),
            ),
          ),
        ],
      ),
    );
  }
}

class _SurahPage extends ConsumerWidget {
  const _SurahPage({required this.surah, required this.palette});

  final int surah;
  final MushafPalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = MushafEngine.surah(surah);
    final info = MushafEngine.surahInfo(surah);
    if (s == null) return const SizedBox.shrink();
    final juz = MushafEngine.juzOfPage(s.startPage);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        context.insets.md,
        context.insets.md,
        context.insets.md,
        context.insets.lg + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Row(
          children: [
            // AppIcon mirrors these arrows in RTL ("left" is drawn pointing
            // right): each arrow points outward, toward the surah it leads to.
            _Arrow(
              palette: palette,
              icon: HugeIcons.strokeRoundedArrowLeft01,
              visible: surah > 1,
            ),
            Expanded(
              child: Text(
                '$surah',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: MushafAssets.surahNameFont,
                  package: MushafAssets.package,
                  fontSize: 46.sp,
                  height: 1.4,
                  color: palette.brand,
                ),
              ),
            ),
            _Arrow(
              palette: palette,
              icon: HugeIcons.strokeRoundedArrowRight01,
              visible: surah < MushafEngine.surahCount,
            ),
          ],
        ),
        SizedBox(height: context.insets.sm),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: context.insets.sm,
          runSpacing: 6.h,
          children: [
            _Fact(palette: palette, text: 'السورة ${AppDigits.of(s.number)}'),
            _Fact(palette: palette, text: s.isMeccan ? 'مكية' : 'مدنية'),
            _Fact(palette: palette, text: '${AppDigits.of(s.ayahCount)} آية'),
            _Fact(
              palette: palette,
              text: 'الصفحة ${AppDigits.of(s.startPage)}',
            ),
            _Fact(palette: palette, text: 'الجزء ${AppDigits.of(juz)}'),
          ],
        ),
        SizedBox(height: context.insets.md),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: palette.brand,
            foregroundColor: palette.onBrand,
            padding: EdgeInsets.symmetric(vertical: 12.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.corners.lg),
            ),
          ),
          onPressed: () {
            Navigator.of(context).pop();
            final first = MushafEngine.ayahOf(surah, 1);
            if (first != null) mushafGoToAyah(ref, first.uq);
          },
          icon: AppIcon(
            HugeIcons.strokeRoundedBookOpen01,
            color: palette.onBrand,
          ),
          label: Text('اذهب إلى سورة ${s.plainName}'),
        ),
        if (info != null && info.names.isNotEmpty)
          _Section(
            palette: palette,
            title: 'أسماؤها',
            text: info.names,
            source: info.namesSource,
          ),
        if (info != null && info.info.isNotEmpty)
          _Section(
            palette: palette,
            title: 'عن السورة',
            text: info.info,
            source: info.infoSource,
          ),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.palette,
    required this.icon,
    required this.visible,
  });

  final MushafPalette palette;
  final AppIconData icon;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    // A hint that the sheet swipes to the neighbouring surahs.
    return Opacity(
      opacity: visible ? 0.5 : 0,
      child: AppIcon(icon, size: 20.sp, color: palette.inkMuted),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.palette, required this.text});

  final MushafPalette palette;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: palette.brand.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(context.corners.xl),
      ),
      child: Text(
        text,
        style: context.textStyles.labelLarge?.copyWith(
          color: palette.brand,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.palette,
    required this.title,
    required this.text,
    required this.source,
  });

  final MushafPalette palette;
  final String title;
  final String text;
  final String source;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: context.insets.md),
      padding: EdgeInsets.all(context.insets.md),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: context.textStyles.titleSmall?.copyWith(
              color: palette.brand,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: context.insets.sm),
          SelectableText(
            text,
            textAlign: TextAlign.justify,
            textDirection: TextDirection.rtl,
            style: context.textStyles.bodyLarge?.copyWith(
              color: palette.ink,
              height: 1.9,
            ),
          ),
          if (source.isNotEmpty) ...[
            SizedBox(height: context.insets.sm),
            Text(
              'المصدر: $source',
              style: context.textStyles.labelSmall?.copyWith(
                color: palette.inkMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
