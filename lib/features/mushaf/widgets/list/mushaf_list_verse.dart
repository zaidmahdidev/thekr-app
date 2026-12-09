import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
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
import 'package:thekr_app/features/mushaf/widgets/verse/mushaf_verse_text.dart';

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
    final books = ref.watch(mushafShelfSourcesProvider);
    final hasNote = ref.watch(
      mushafNotesProvider.select((n) => n.containsKey(uq)),
    );
    final book = books.isEmpty ? null : books.first;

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
                Row(
                  children: [
                    _NumberBadge(number: ayah.number, palette: palette),
                    const Spacer(),
                    if (hasNote)
                      _IconAction(
                        icon: HugeIcons.strokeRoundedNote01,
                        tooltip: 'الملاحظة',
                        color: palette.accent,
                        onTap: () => showMushafNoteEditor(context, uq),
                      ),
                    _IconAction(
                      icon: HugeIcons.strokeRoundedPlay,
                      tooltip: 'استماع',
                      color: palette.inkMuted,
                      onTap: () =>
                          ref.read(mushafAudioProvider.notifier).playFrom(uq),
                    ),
                    _IconAction(
                      icon: HugeIcons.strokeRoundedMoreHorizontal,
                      tooltip: 'خيارات الآية',
                      color: palette.inkMuted,
                      onTap: widget.onOpen,
                    ),
                  ],
                ),
                MushafVerseText(
                  ayah: ayah,
                  palette: palette,
                  fontSize: quranSize.sp * 0.85,
                  alignment: WrapAlignment.start,
                  height: kMushafLineHeight,
                ),
                if (book != null)
                  _Tafsir(
                    palette: palette,
                    bookName: book.name,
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
    required this.text,
    required this.size,
    required this.expanded,
    required this.onToggle,
  });

  final MushafPalette palette;
  final String bookName;
  final AsyncValue<String?> text;
  final double size;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final value = text.value;
    if (value == null) return const SizedBox.shrink();
    final style = context.textStyles.bodyMedium?.copyWith(
      color: palette.inkMuted,
      fontSize: (size - 1).sp,
      height: 1.8,
    );
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        margin: EdgeInsets.only(top: context.insets.sm),
        padding: EdgeInsets.all(context.insets.sm),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(context.corners.md),
        ),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                bookName,
                style: context.textStyles.labelSmall?.copyWith(
                  color: palette.brand,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                value,
                maxLines: expanded ? null : 3,
                overflow: expanded ? null : TextOverflow.ellipsis,
                textAlign: TextAlign.justify,
                textDirection: TextDirection.rtl,
                style: style,
              ),
              if (!expanded && value.length > 160)
                Text(
                  'المزيد',
                  style: context.textStyles.labelMedium?.copyWith(
                    color: palette.brand,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.number, required this.palette});

  final int number;
  final MushafPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: palette.brand.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(context.corners.xl),
      ),
      child: Text(
        AppDigits.of(number),
        style: context.textStyles.labelMedium?.copyWith(
          color: palette.brand,
          fontWeight: FontWeight.bold,
        ),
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
