import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tafsir_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_book_tabs.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_card.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_nav_bar.dart';
import 'package:thekr_app/features/mushaf/widgets/verse/mushaf_verse_text.dart';

/// One verse in the tafsir reader: the verse as in the Mushaf, the books
/// as tabs that stay pinned while reading (the chosen one stays chosen from
/// verse to verse), and that book's tafsir set like a book's page.
class MushafTafsirVersePage extends ConsumerWidget {
  const MushafTafsirVersePage({
    super.key,
    required this.ayah,
    required this.palette,
    required this.onOpenLibrary,
    required this.onVerseOptions,
  });

  final MushafAyah ayah;
  final MushafPalette palette;
  final VoidCallback onOpenLibrary;

  /// A long press on the verse: its options sheet.
  final VoidCallback onVerseOptions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(mushafTafsirReaderBooksProvider);
    final book = ref.watch(mushafTafsirReaderBookProvider);
    // Books with nothing on this verse. Only the books of word meanings
    // and of the reasons of revelation can be (and they are small): the
    // full tafsirs are not loaded for this.
    final empty = {
      for (final b in books)
        if (b.wordMeanings || b.reasons)
          if (ref.watch(
                mushafTafsirTextProvider((
                  source: b,
                  surah: ayah.surah,
                  ayah: ayah.number,
                )),
              )
              case AsyncData(:final value) when value == null)
            b.id,
    };
    final quranSize = ref.watch(
      mushafTafsirFontsProvider.select((f) => f.quran),
    );

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            context.insets.md,
            context.insets.sm,
            context.insets.md,
            context.insets.md,
          ),
          sliver: SliverToBoxAdapter(
            // The verse straight on the page, like the tafsir under it; a
            // long press opens its options, as in the Mushaf.
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: onVerseOptions,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: context.insets.sm),
                child: MushafVerseText(
                  ayah: ayah,
                  palette: palette,
                  fontSize: quranSize.sp * 0.85,
                  height: 2,
                ),
              ),
            ),
          ),
        ),
        SliverPersistentHeader(
          pinned: true,
          delegate: _TabsHeader(
            MushafTafsirBookTabs(
              palette: palette,
              books: books,
              selectedId: book?.id,
              empty: empty,
              onBook: (id) => setMushafTafsirReaderBook(ref, id),
              onLibrary: onOpenLibrary,
            ),
          ),
        ),
        if (book != null)
          SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: MushafTafsirCard(
                key: ValueKey(book.id),
                palette: palette,
                source: book,
                ayah: ayah,
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: SizedBox(
            height:
                MushafTafsirNavBar.clearance +
                MediaQuery.paddingOf(context).bottom,
          ),
        ),
      ],
    );
  }
}

class _TabsHeader extends SliverPersistentHeaderDelegate {
  _TabsHeader(this.child);

  final MushafTafsirBookTabs child;

  @override
  double get minExtent => MushafTafsirBookTabs.height;

  @override
  double get maxExtent => MushafTafsirBookTabs.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      child;

  @override
  bool shouldRebuild(_TabsHeader old) => true;
}
