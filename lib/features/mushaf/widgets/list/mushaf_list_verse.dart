import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_audio_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_collections_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_highlight_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_note_editor.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tafsir_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_basmala.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_line_view.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_surah_banner.dart';
import 'package:thekr_app/features/mushaf/widgets/surah_info/mushaf_surah_info_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/list/mushaf_list_tafsir_picker.dart';
import 'package:thekr_app/features/mushaf/widgets/verse/mushaf_verse_text.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_span_chip.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_text.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// One verse in list mode: the surah banner above the first verse of a
/// surah, the verse in the Uthmani script, its actions, and the tafsir of
/// the first book on the user's shelf (folded to a few lines).
class MushafListVerse extends ConsumerStatefulWidget {
  const MushafListVerse({
    super.key,
    required this.ayah,
    required this.palette,
    required this.onTap,
    required this.onOpen,
  });

  final MushafAyah ayah;
  final MushafPalette palette;

  /// Tap on the card (the screen toggles the bars or pauses auto-scroll).
  final VoidCallback onTap;

  /// Long press or the menu button: open the verse sheet.
  final VoidCallback onOpen;

  @override
  ConsumerState<MushafListVerse> createState() => _MushafListVerseState();
}

class _MushafListVerseState extends ConsumerState<MushafListVerse> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final ayah = widget.ayah;
    final uq = ayah.uq;
    final highlight = ref.watch(
      mushafHighlightProvider.select(
        (h) => h.selected.contains(uq)
            ? 2
            : h.playing == uq
            ? 1
            : h.pulse == uq
            ? 3
            : 0,
      ),
    );
    final mark = ref.watch(mushafHighlightProvider.select((h) => h.marks[uq]));
    final quranSize = ref.watch(
      mushafTafsirFontsProvider.select((f) => f.quran),
    );
    final tafsirSize = ref.watch(
      mushafTafsirFontsProvider.select((f) => f.tafsir),
    );
    final hasNote = ref.watch(
      mushafNotesProvider.select((n) => n.containsKey(uq)),
    );
    final book = ref.watch(mushafListTafsirProvider);
    final span = book == null
        ? null
        : ref
              .watch(
                mushafTafsirSpanProvider((
                  source: book,
                  surah: ayah.surah,
                  ayah: ayah.number,
                )),
              )
              .value;

    final background = switch (highlight) {
      1 => palette.recitation,
      2 => palette.selection,
      3 => palette.accent.withValues(alpha: 0.25),
      _ => Colors.transparent,
    };
    final startsSurah = ayah.number == 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (startsSurah) ...[
          SizedBox(height: context.insets.md),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.insets.md),
            child: FittedBox(
              child: SizedBox(
                width: 360,
                child: MushafSurahBanner(
                  surah: ayah.surah,
                  palette: palette,
                  onTap: () => showMushafSurahInfo(context, ayah.surah),
                ),
              ),
            ),
          ),
          // Al-Fatiha's basmala is its first verse; at-Tawbah has none.
          if (ayah.surah != 1 && ayah.surah != 9)
            FittedBox(
              child: SizedBox(
                width: 360,
                child: MushafBasmalaLine(surah: ayah.surah, palette: palette),
              ),
            ),
        ],
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onLongPress: () {
            widget.onOpen();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            margin: EdgeInsets.symmetric(
              horizontal: context.insets.sm,
              vertical: 2.h,
            ),
            padding: EdgeInsets.fromLTRB(
              context.insets.md,
              context.insets.sm,
              context.insets.md,
              context.insets.sm,
            ),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(context.corners.lg),
              border: mark == null
                  ? null
                  : BorderDirectional(start: BorderSide(color: mark, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MushafVerseText(
                  ayah: ayah,
                  palette: palette,
                  fontSize: quranSize.sp * 0.85,
                  alignment: WrapAlignment.start,
                  height: kMushafLineHeight,
                ),
                // A commentary the book wrote for several verses together
                // comes once, after the last of them.
                if (book != null && (span == null || span.to == ayah.number))
                  _Tafsir(
                    palette: palette,
                    bookName: book.name,
                    wordMeanings: book.wordMeanings,
                    reasons: book.reasons,
                    span: mushafTafsirSpanLabel(span),
                    text: ref.watch(
                      mushafTafsirTextProvider((
                        source: book,
                        surah: ayah.surah,
                        ayah: ayah.number,
                      )),
                    ),
                    size: tafsirSize,
                    expanded: _expanded,
                    onToggle: () => setState(() => _expanded = !_expanded),
                    onChooseBook: () => showMushafListTafsirPicker(context),
                  ),
                // Quiet actions at the end of the card.
                Row(
                  children: [
                    const Spacer(),
                    if (hasNote)
                      _IconAction(
                        icon: HugeIcons.strokeRoundedNote01,
                        tooltip: context.l10n.qNote2,
                        color: palette.accent,
                        onTap: () => showMushafNoteEditor(context, uq),
                      ),
                    // Always here, so a tafsir turned off can be turned on.
                    _IconAction(
                      icon: HugeIcons.strokeRoundedBookOpen01,
                      tooltip: context.l10n.qTafsirUnderTheVerses,
                      color: book == null ? palette.brand : palette.inkMuted,
                      onTap: () => showMushafListTafsirPicker(context),
                    ),
                    _IconAction(
                      icon: HugeIcons.strokeRoundedPlay,
                      tooltip: context.l10n.qListenFromThisVerse,
                      color: palette.inkMuted,
                      onTap: () =>
                          ref.read(mushafAudioProvider.notifier).playFrom(uq),
                    ),
                    _IconAction(
                      icon: HugeIcons.strokeRoundedMoreHorizontal,
                      tooltip: context.l10n.qVerseOptions,
                      color: palette.inkMuted,
                      onTap: widget.onOpen,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Divider(
          height: 1,
          indent: context.insets.lg,
          endIndent: context.insets.lg,
          color: palette.frame.withValues(alpha: 0.12),
        ),
      ],
    );
  }
}

class _Tafsir extends StatelessWidget {
  const _Tafsir({
    required this.palette,
    required this.bookName,
    required this.wordMeanings,
    required this.reasons,
    required this.span,
    required this.text,
    required this.size,
    required this.expanded,
    required this.onToggle,
    required this.onChooseBook,
  });

  final MushafPalette palette;
  final String bookName;
  final AsyncValue<String?> text;
  final double size;

  /// A book of word meanings (as-Siraj).
  final bool wordMeanings;

  /// The reasons of revelation: under the verses, the narrations without
  /// their chains (the tafsir screen can show them).
  final bool reasons;

  /// «تفسير الآيات ٢–٣ معًا» for a commentary shared by several verses.
  final String? span;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onChooseBook;

  static const _foldedLines = 4;

  @override
  Widget build(BuildContext context) {
    final value = text.value;
    if (value == null || value.trim().isEmpty) return const SizedBox.shrink();
    final style = context.textStyles.bodyMedium?.copyWith(
      color: palette.ink.withValues(alpha: 0.85),
      fontSize: (size - 1).sp,
      height: 1.85,
    );
    final long = value.length > 220;

    return Container(
      margin: EdgeInsets.only(top: context.insets.sm),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.md),
      ),
      clipBehavior: Clip.antiAlias,
      // The rule beside the text, as tall as the block at every moment (also
      // while the text folds or unfolds).
      child: Stack(
        children: [
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            width: 3.w,
            child: ColoredBox(color: palette.brand.withValues(alpha: 0.6)),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(start: 3.w),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                context.insets.sm + 2.w,
                context.insets.sm,
                context.insets.sm + 2.w,
                context.insets.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: InkWell(
                      onTap: onChooseBook,
                      borderRadius: BorderRadius.circular(context.corners.xl),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              bookName,
                              style: context.textStyles.labelMedium?.copyWith(
                                color: palette.brand,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 2.w),
                            AppIcon(
                              HugeIcons.strokeRoundedArrowDown01,
                              size: 14.sp,
                              color: palette.brand,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (span != null)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 4.h),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: MushafTafsirSpanChip(
                          palette: palette,
                          label: span!,
                        ),
                      ),
                    ),
                  SizedBox(height: 2.h),
                  GestureDetector(
                    onTap: long ? onToggle : null,
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: MushafTafsirText(
                        text: value,
                        palette: palette,
                        wordMeanings: wordMeanings,
                        hideChains: reasons,
                        hadith: reasons,
                        maxLines: expanded || !long ? null : _foldedLines,
                        style: style,
                      ),
                    ),
                  ),
                  if (long)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: onToggle,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          foregroundColor: palette.brand,
                        ),
                        child: Text(expanded ? context.l10n.qShowLess : context.l10n.qMore),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  final AppIconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: () {
        onTap();
      },
      icon: AppIcon(icon, size: 18.sp, color: color),
    );
  }
}
