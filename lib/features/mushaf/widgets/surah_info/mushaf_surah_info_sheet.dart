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
import 'package:thekr_app/features/mushaf/providers/mushaf_audio_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_button.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_line_view.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_surah_banner.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_surah_details_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_surah_details_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_text.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// About a surah (opened from its banner): swipe sideways, or tap a
/// neighbour's name, for the surahs before and after it.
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

  void _turn(int surah) => _controller.animateToPage(
    surah - 1,
    duration: const Duration(milliseconds: 280),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);

    return MushafSheet(
      fill: true,
      padded: false,
      title: context.l10n.qSurahInformation,
      child: PageView.builder(
        controller: _controller,
        itemCount: MushafEngine.surahCount,
        itemBuilder: (context, i) =>
            _SurahPage(surah: i + 1, palette: palette, onTurn: _turn),
      ),
    );
  }
}

class _SurahPage extends ConsumerWidget {
  const _SurahPage({
    required this.surah,
    required this.palette,
    required this.onTurn,
  });

  final int surah;
  final MushafPalette palette;
  final ValueChanged<int> onTurn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = MushafEngine.surah(surah);
    final info = MushafEngine.surahInfo(surah);
    // The full information, section by section; the library's two texts
    // stand in if it cannot be read.
    final details = ref.watch(mushafSurahDetailsProvider(surah)).value;
    if (s == null) return const SizedBox.shrink();
    final juz = MushafEngine.juzOfPage(s.startPage);
    final first = MushafEngine.ayahOf(surah, 1);
    final last = MushafEngine.ayahOf(surah, s.ayahCount);

    // This surah being recited now: the button pauses and resumes it.
    final audio = ref.watch(mushafAudioProvider);
    final plan = audio.plan;
    final hearing =
        audio.active &&
        plan != null &&
        first != null &&
        last != null &&
        plan.fromUq >= first.uq &&
        plan.toUq <= last.uq;

    final previous = surah > 1 ? MushafEngine.surah(surah - 1) : null;
    final next = surah < MushafEngine.surahCount
        ? MushafEngine.surah(surah + 1)
        : null;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        context.insets.md,
        context.insets.sm,
        context.insets.md,
        context.insets.lg + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        // The banner a little larger than on a Mushaf page (laid out 13
        // font sizes wide instead of the page's 17), so it is taller and its
        // name bigger at the same width.
        FittedBox(
          child: SizedBox(
            width: kMushafBaseFontSize * 13,
            child: MushafSurahBanner(surah: surah, palette: palette),
          ),
        ),
        // The neighbours, to step through the surahs.
        Row(
          children: [
            Expanded(
              child: _Neighbour(
                palette: palette,
                name: previous?.plainName,
                // AppIcon mirrors these arrows in RTL: each points outward,
                // toward the surah it leads to.
                icon: HugeIcons.strokeRoundedArrowLeft01,
                onTap: () => onTurn(surah - 1),
              ),
            ),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: _Neighbour(
                  palette: palette,
                  name: next?.plainName,
                  icon: HugeIcons.strokeRoundedArrowRight01,
                  iconFirst: false,
                  onTap: () => onTurn(surah + 1),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: context.insets.sm),
        _Facts(
          palette: palette,
          facts: [
            (context.l10n.qRevelation, s.isMeccan ? context.l10n.qMeccan : context.l10n.qMedinan),
            (context.l10n.qVerses2, AppDigits.of(s.ayahCount)),
            (context.l10n.qOrder, AppDigits.of(s.number)),
            (context.l10n.qJuz2, AppDigits.of(juz)),
            (context.l10n.qPage, AppDigits.of(s.startPage)),
          ],
        ),
        SizedBox(height: context.insets.md),
        Row(
          children: [
            Expanded(
              child: MushafButton(
                label: context.l10n.qRead,
                icon: HugeIcons.strokeRoundedBookOpen01,
                onPressed: first == null
                    ? null
                    : () {
                        Navigator.of(context).pop();
                        mushafGoToAyah(ref, first.uq);
                      },
              ),
            ),
            SizedBox(width: context.insets.sm),
            Expanded(
              child: MushafButton(
                kind: MushafButtonKind.secondary,
                label: hearing
                    ? (audio.playing ? context.l10n.qPause : context.l10n.commonResume)
                    : context.l10n.qListen2,
                icon: hearing && audio.playing
                    ? HugeIcons.strokeRoundedPause
                    : HugeIcons.strokeRoundedHeadphones,
                onPressed: first == null || last == null
                    ? null
                    : () {
                        final notifier = ref.read(mushafAudioProvider.notifier);
                        if (hearing) {
                          notifier.togglePause();
                          return;
                        }
                        notifier.play(
                          MushafPlayPlan(fromUq: first.uq, toUq: last.uq),
                        );
                        // Reading along: the surah's first page.
                        Navigator.of(context).pop();
                        mushafGoToAyah(ref, first.uq);
                      },
              ),
            ),
          ],
        ),
        if (details != null &&
            (details.descent != null || details.words != null)) ...[
          SizedBox(height: context.insets.sm),
          Text(
            [
              if (details.descent != null)
                context.l10n.descentOrder(AppDigits.of(details.descent!)),
              if (details.words != null)
                context.l10n.surahWords(AppDigits.of(details.words!)),
            ].join(' · '),
            textAlign: TextAlign.center,
            style: context.textStyles.labelMedium?.copyWith(
              color: palette.inkMuted,
            ),
          ),
        ],
        if (details != null && details.sections.isNotEmpty) ...[
          for (final (i, (title, text)) in details.sections.indexed)
            _Section(
              palette: palette,
              title: '${AppDigits.of(i + 1)}. $title',
              text: text,
              source: '',
            ),
          SizedBox(height: context.insets.lg),
          Text(
            context.l10n.sourceLabel(MushafSurahDetailsEngine.source),
            textAlign: TextAlign.center,
            style: context.textStyles.labelSmall?.copyWith(
              color: palette.inkMuted,
            ),
          ),
        ] else ...[
          if (info != null && info.names.isNotEmpty)
            _Section(
              palette: palette,
              title: context.l10n.surahSectionNames,
              text: info.names,
              source: info.namesSource,
            ),
          if (info != null && info.info.isNotEmpty)
            _Section(
              palette: palette,
              title: context.l10n.qAboutTheSurah,
              text: info.info,
              source: info.infoSource,
            ),
        ],
      ],
    );
  }
}

/// The surah before or after, by name: a tap turns to it.
class _Neighbour extends StatelessWidget {
  const _Neighbour({
    required this.palette,
    required this.name,
    required this.icon,
    required this.onTap,
    this.iconFirst = true,
  });

  final MushafPalette palette;
  final String? name;
  final AppIconData icon;
  final VoidCallback onTap;
  final bool iconFirst;

  @override
  Widget build(BuildContext context) {
    if (name == null) return const SizedBox.shrink();
    final arrow = AppIcon(icon, size: 16.sp, color: palette.inkMuted);
    final label = Text(
      name!,
      style: context.textStyles.labelMedium?.copyWith(color: palette.inkMuted),
    );
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.corners.md),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 6.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: iconFirst
              ? [arrow, SizedBox(width: 2.w), label]
              : [label, SizedBox(width: 2.w), arrow],
        ),
      ),
    );
  }
}

/// The surah's facts in one row: a small label over each value.
class _Facts extends StatelessWidget {
  const _Facts({required this.palette, required this.facts});

  final MushafPalette palette;
  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.lg),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (var i = 0; i < facts.length; i++) ...[
              if (i > 0)
                VerticalDivider(
                  width: 1,
                  indent: 4.h,
                  endIndent: 4.h,
                  color: palette.frame.withValues(alpha: 0.18),
                ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      facts[i].$1,
                      style: context.textStyles.labelSmall?.copyWith(
                        color: palette.inkMuted,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      facts[i].$2,
                      style: context.textStyles.titleSmall?.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A titled text about the surah, whole.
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
    return Padding(
      padding: EdgeInsets.only(top: context.insets.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 3.w,
                height: 16.h,
                decoration: BoxDecoration(
                  color: palette.accent,
                  borderRadius: BorderRadius.circular(context.corners.sm),
                ),
              ),
              SizedBox(width: context.insets.sm),
              Text(
                title,
                style: context.textStyles.titleSmall?.copyWith(
                  color: palette.accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: context.insets.sm),
          MushafTafsirText(
            text: text,
            palette: palette,
            selectable: true,
            hadith: true,
            // Larger than body text: read at leisure, by every age.
            style: context.textStyles.bodyLarge?.copyWith(
              color: palette.ink,
              fontSize: 17.sp,
              height: 1.9,
            ),
          ),
          if (source.isNotEmpty) ...[
            SizedBox(height: context.insets.sm),
            Text(
              context.l10n.sourceLabel(source),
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
