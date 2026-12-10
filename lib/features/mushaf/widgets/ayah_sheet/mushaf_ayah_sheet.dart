import 'package:flutter/material.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet_header.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/utils/constants/app_icons.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/core/widgets/toast_utils.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_audio_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_audio_panel.dart';
import 'package:thekr_app/features/mushaf/widgets/ayah_sheet/mushaf_sheet_action.dart';
import 'package:thekr_app/features/mushaf/widgets/ayah_sheet/mushaf_word_panel.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_page_frame.dart';
import 'package:thekr_app/features/mushaf/widgets/share/mushaf_share_studio.dart';
import 'package:thekr_app/features/mushaf/widgets/verse/mushaf_verse_text.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_word_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/ayah_sheet/mushaf_sheet_verse_strip.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_word_engine.dart';

/// Hooks the sheet calls into features that live elsewhere (collections,
/// notes, tafsir), so the sheet does not depend on how they are built.
class MushafAyahSheetHooks {
  /// Row of category chips for the verses, or null to hide the row.
  final Widget Function(List<int> ayahUqs)? collections;
  final void Function(BuildContext context, int ayahUq)? onNote;
  final void Function(BuildContext context, int ayahUq)? onTafsir;

  const MushafAyahSheetHooks({this.collections, this.onNote, this.onTafsir});
}

/// Opens the sheet for the selected verses ([ayahUqs] in Mushaf order: one
/// verse after a long press, several after a long press and drag).
Future<void> showMushafAyahSheet(
  BuildContext context, {
  required List<int> ayahUqs,
  MushafAyahSheetHooks hooks = const MushafAyahSheetHooks(),
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    // Light dim: the highlighted verse stays visible behind the sheet.
    barrierColor: Colors.black.withValues(alpha: 0.32),
    builder: (_) => MushafAyahSheet(ayahUqs: ayahUqs, hooks: hooks),
  );
}

class MushafAyahSheet extends ConsumerStatefulWidget {
  const MushafAyahSheet({
    super.key,
    required this.ayahUqs,
    required this.hooks,
  });

  final List<int> ayahUqs;
  final MushafAyahSheetHooks hooks;

  @override
  ConsumerState<MushafAyahSheet> createState() => _MushafAyahSheetState();
}

class _MushafAyahSheetState extends ConsumerState<MushafAyahSheet> {
  MushafWord? _word;

  List<MushafAyah> get _ayahs => [
    for (final uq in widget.ayahUqs) ?MushafEngine.ayah(uq),
  ];

  bool get _isRange => widget.ayahUqs.length > 1;

  /// "﴿text﴾ ﴿text﴾" and "[البقرة: 1-5]".
  (String, String) _textAndReference() {
    final ayahs = _ayahs;
    final text = ayahs.map((a) => '﴿${a.text}﴾').join(' ');
    final first = ayahs.first;
    final last = ayahs.last;
    final surah = MushafEngine.surah(first.surah)?.plainName ?? '';
    final numbers = first.uq == last.uq
        ? AppDigits.of(first.number)
        : first.surah == last.surah
        ? '${AppDigits.of(first.number)}-${AppDigits.of(last.number)}'
        : '${AppDigits.of(first.number)} - '
              '${MushafEngine.surah(last.surah)?.plainName ?? ''} ${AppDigits.of(last.number)}';
    return (text, '[$surah: $numbers]');
  }

  void _copy() {
    final (text, reference) = _textAndReference();
    Clipboard.setData(ClipboardData(text: '$text\n$reference'));
    showToast(text: _isRange ? 'تم نسخ الآيات' : 'تم نسخ الآية');
  }

  /// Opens the sharing studio on the selected verses, in place of this
  /// sheet (no sheet over a sheet).
  void _share() {
    final navigator = Navigator.of(context);
    navigator.pop();
    showMushafShareStudio(
      navigator.context,
      fromUq: widget.ayahUqs.first,
      toUq: widget.ayahUqs.last,
    );
  }

  void _play({required bool continuous}) {
    final audio = ref.read(mushafAudioProvider.notifier);
    if (_isRange) {
      audio.play(
        MushafPlayPlan(fromUq: widget.ayahUqs.first, toUq: widget.ayahUqs.last),
      );
    } else if (continuous) {
      audio.playFrom(widget.ayahUqs.first);
    } else {
      audio.playAyah(widget.ayahUqs.first);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final ayahs = _ayahs;
    if (ayahs.isEmpty) return const SizedBox.shrink();
    final first = ayahs.first;
    final last = ayahs.last;
    final surah = MushafEngine.surah(first.surah);

    // One verse: its words, and the chosen one (the first until the user
    // taps another, so the word tabs answer at once).
    final words = _isRange
        ? const <MushafSheetWord>[]
        : ref.watch(mushafSheetWordsProvider(first)).valueOrNull ??
              const <MushafSheetWord>[];
    final word = _word ?? words.firstOrNull?.word;

    void step(int delta) {
      final i = words.indexWhere((w) => w.word.number == word?.number);
      final next = i + delta;
      if (i < 0 || next < 0 || next >= words.length) return;
      setState(() => _word = words[next].word);
    }

    final title = _isRange
        ? '${surah?.plainName ?? ''} · من آية ${AppDigits.of(first.number)} '
              'إلى ${AppDigits.of(last.number)}'
        : '${surah?.plainName ?? ''} · آية ${AppDigits.of(first.number)}';

    final media = MediaQuery.of(context);
    // A fixed height: the sheet does not grow or shrink with the verse or
    // the word's information; long content scrolls inside its own box.
    final height = (media.size.height - media.padding.top) * 0.86;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.corners.xl),
        ),
        boxShadow: context.shadows.medium,
      ),
      child: Column(
        children: [
          MushafSheetHeader(
            palette: palette,
            title: title,
            subtitle: mushafJuzName(first.juz),
            actions: [
              IconButton(
                tooltip: 'مشاركة',
                onPressed: _share,
                icon: AppIcon(
                  AppIcons.share,
                  size: 22.sp,
                  color: palette.inkMuted,
                ),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                context.insets.md,
                context.insets.sm,
                context.insets.md,
                context.insets.md,
              ),
              children: [
                if (_isRange)
                  _RangeVerses(ayahs: ayahs, palette: palette)
                else ...[
                  if (words.isEmpty)
                    SizedBox(
                      height: MushafSheetVerseStrip.height,
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: palette.brand,
                        ),
                      ),
                    )
                  else
                    MushafSheetVerseStrip(
                      words: words,
                      palette: palette,
                      selectedWord: word?.number,
                      onWord: (w) => setState(() => _word = w),
                    ),
                  SizedBox(height: context.insets.sm),
                  MushafWordPanel(
                    palette: palette,
                    word: word,
                    wordCount: words.isEmpty ? null : words.length,
                    onStep: step,
                  ),
                ],
                if (widget.hooks.collections != null) ...[
                  SizedBox(height: context.insets.md),
                  widget.hooks.collections!(widget.ayahUqs),
                ],
                SizedBox(height: context.insets.md),
                Row(
                  children: [
                    if (!_isRange && widget.hooks.onNote != null)
                      Expanded(
                        child: MushafSheetAction(
                          palette: palette,
                          icon: HugeIcons.strokeRoundedNote01,
                          label: 'ملاحظة',
                          onTap: () => widget.hooks.onNote!(context, first.uq),
                        ),
                      ),
                    if (widget.hooks.onTafsir != null)
                      Expanded(
                        child: MushafSheetAction(
                          palette: palette,
                          icon: HugeIcons.strokeRoundedBookOpen01,
                          label: 'التفسير',
                          onTap: () =>
                              widget.hooks.onTafsir!(context, first.uq),
                        ),
                      ),
                    Expanded(
                      child: MushafSheetAction(
                        palette: palette,
                        icon: HugeIcons.strokeRoundedCopy01,
                        label: 'نسخ',
                        onTap: _copy,
                      ),
                    ),
                    Expanded(
                      child: MushafSheetAction(
                        palette: palette,
                        icon: AppIcons.share,
                        label: 'مشاركة',
                        onTap: _share,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Listening, always at hand at the foot of the sheet: the same
          // choices as the reader's headphones button.
          Container(
            padding: EdgeInsets.fromLTRB(
              context.insets.md,
              context.insets.sm,
              context.insets.md,
              context.insets.sm + media.padding.bottom,
            ),
            decoration: BoxDecoration(
              color: palette.surface,
              border: Border(
                top: BorderSide(
                  color: palette.inkMuted.withValues(alpha: 0.12),
                ),
              ),
            ),
            child: _AudioRow(
              palette: palette,
              isRange: _isRange,
              onPlay: () => _play(continuous: false),
              onContinue: () => _play(continuous: true),
              onOptions: () {
                Navigator.of(context).pop();
                showMushafAudioPanel(
                  context,
                  startUq: first.uq,
                  endUq: _isRange ? last.uq : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Several verses in the Hafs font, one after the other.
class _RangeVerses extends StatelessWidget {
  const _RangeVerses({required this.ayahs, required this.palette});

  final List<MushafAyah> ayahs;
  final MushafPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.insets.md),
      height: MushafSheetVerseStrip.height + MushafWordPanel.contentHeight,
      decoration: BoxDecoration(
        color: palette.page,
        borderRadius: BorderRadius.circular(context.corners.lg),
        border: Border.all(color: palette.frame.withValues(alpha: 0.18)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final a in ayahs)
              MushafVerseText(ayah: a, palette: palette, fontSize: 19.sp),
          ],
        ),
      ),
    );
  }
}

class _AudioRow extends ConsumerWidget {
  const _AudioRow({
    required this.palette,
    required this.isRange,
    required this.onPlay,
    required this.onContinue,
    required this.onOptions,
  });

  final MushafPalette palette;
  final bool isRange;
  final VoidCallback onPlay;
  final VoidCallback onContinue;
  final VoidCallback onOptions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reciter = ref.watch(mushafAudioProvider.select((s) => s.reciter));
    return Container(
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(context.corners.md),
              onTap: onOptions,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                child: Row(
                  children: [
                    AppIcon(
                      HugeIcons.strokeRoundedHeadphones,
                      size: 22.sp,
                      color: palette.brand,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reciter.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.labelLarge?.copyWith(
                              color: palette.ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'من / إلى · التكرار · السرعة',
                            style: context.textStyles.labelSmall?.copyWith(
                              color: palette.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (!isRange)
            TextButton(
              onPressed: onContinue,
              child: Text(
                'استمرار',
                style: context.textStyles.labelLarge?.copyWith(
                  color: palette.brand,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Tooltip(
            message: isRange ? 'تشغيل الآيات' : 'تشغيل الآية',
            child: Material(
              color: palette.brand,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  onPlay();
                },
                child: SizedBox.square(
                  dimension: 46.w,
                  child: AppIcon(
                    HugeIcons.strokeRoundedPlay,
                    size: 22.sp,
                    color: palette.onBrand,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
