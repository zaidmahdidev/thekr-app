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
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_surah_banner.dart';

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
      title: 'معلومات السورة',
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
        FittedBox(
          child: SizedBox(
            width: 360,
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
            ('نزولها', s.isMeccan ? 'مكية' : 'مدنية'),
            ('آياتها', AppDigits.of(s.ayahCount)),
            ('ترتيبها', AppDigits.of(s.number)),
            ('الجزء', AppDigits.of(juz)),
            ('الصفحة', AppDigits.of(s.startPage)),
          ],
        ),
        SizedBox(height: context.insets.md),
        Row(
          children: [
            Expanded(
              child: MushafButton(
                label: 'اقرأ',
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
                    ? (audio.playing ? 'إيقاف مؤقت' : 'متابعة')
                    : 'استمع',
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

/// A titled text about the surah; a long one opens folded.
class _Section extends StatefulWidget {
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
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  static const _folded = 6;
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final long = widget.text.length > 360;
    final style = context.textStyles.bodyLarge?.copyWith(
      color: palette.ink,
      height: 1.9,
    );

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
                widget.title,
                style: context.textStyles.titleSmall?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: context.insets.sm),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _open || !long
                ? SelectableText(
                    widget.text,
                    textAlign: TextAlign.justify,
                    textDirection: TextDirection.rtl,
                    style: style,
                  )
                : Text(
                    widget.text,
                    maxLines: _folded,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.justify,
                    textDirection: TextDirection.rtl,
                    style: style,
                  ),
          ),
          Row(
            children: [
              if (widget.source.isNotEmpty)
                Expanded(
                  child: Text(
                    'المصدر: ${widget.source}',
                    style: context.textStyles.labelSmall?.copyWith(
                      color: palette.inkMuted,
                    ),
                  ),
                )
              else
                const Spacer(),
              if (long)
                TextButton(
                  onPressed: () => setState(() => _open = !_open),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: palette.brand,
                  ),
                  child: Text(_open ? 'عرض أقل' : 'المزيد'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
