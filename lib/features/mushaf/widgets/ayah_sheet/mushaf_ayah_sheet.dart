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
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_reciter_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/ayah_sheet/mushaf_sheet_audio_bar.dart';
import 'package:thekr_app/features/mushaf/widgets/ayah_sheet/mushaf_sheet_verse_strip.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_word_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_highlight_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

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

  @override
  void initState() {
    super.initState();
    // Opened by a long press on a word: that word, not the verse's first.
    final pressed = ref.read(mushafPressedWordProvider);
    if (pressed != null &&
        !_isRange &&
        pressed.ayahUq == widget.ayahUqs.first) {
      _word = pressed;
    }
    Future.microtask(() {
      if (mounted) ref.read(mushafPressedWordProvider.notifier).state = null;
    });
  }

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
    showToast(text: _isRange ? context.l10n.qVersesCopied : context.l10n.qVerseCopied);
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
      // On to the end of the Quran, surah by surah.
      audio.playFrom(widget.ayahUqs.first, onward: true);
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
        ? context.l10n.rangeTitle(
            surah?.displayName ?? '',
            AppDigits.of(first.number),
            AppDigits.of(last.number),
          )
        : context.l10n.surahVerse(
            surah?.displayName ?? '',
            AppDigits.of(first.number),
          );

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
                tooltip: context.l10n.commonShare,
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
                          label: context.l10n.qNote,
                          onTap: () => widget.hooks.onNote!(context, first.uq),
                        ),
                      ),
                    if (widget.hooks.onTafsir != null)
                      Expanded(
                        child: MushafSheetAction(
                          palette: palette,
                          icon: HugeIcons.strokeRoundedBookOpen01,
                          label: context.l10n.qTafsir,
                          onTap: () =>
                              widget.hooks.onTafsir!(context, first.uq),
                        ),
                      ),
                    Expanded(
                      child: MushafSheetAction(
                        palette: palette,
                        icon: HugeIcons.strokeRoundedCopy01,
                        label: context.l10n.commonCopy,
                        onTap: _copy,
                      ),
                    ),
                    Expanded(
                      child: MushafSheetAction(
                        palette: palette,
                        icon: AppIcons.share,
                        label: context.l10n.commonShare,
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
            child: MushafSheetAudioBar(
              palette: palette,
              isRange: _isRange,
              onPlay: () => _play(continuous: false),
              onContinue: () => _play(continuous: true),
              onReciter: () async {
                final picked = await showMushafReciters(context);
                if (picked != null) {
                  await ref
                      .read(mushafAudioProvider.notifier)
                      .setReciter(picked);
                }
              },
              // The passage from here: to the end of the surah, or the
              // verses selected; adjusted in the listening panel.
              onPassage: () {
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
