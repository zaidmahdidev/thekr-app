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

/// One verse in the tafsir reader: the verse as in the Mushaf on its own
/// page, the books as tabs that stay pinned while reading (the chosen one
/// stays chosen from verse to verse), and that book's tafsir set like a
/// book's page.
class MushafTafsirVersePage extends ConsumerWidget {
  const MushafTafsirVersePage({
    super.key,
    required this.ayah,
    required this.palette,
    required this.onOpenLibrary,
  });

  final MushafAyah ayah;
  final MushafPalette palette;
  final VoidCallback onOpenLibrary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(mushafTafsirReaderBooksProvider);
    final book = ref.watch(mushafTafsirReaderBookProvider);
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
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.insets.md,
                vertical: context.insets.md,
              ),
              decoration: BoxDecoration(
                color: palette.page,
                borderRadius: BorderRadius.circular(context.corners.xl),
                border: Border.all(
                  color: palette.frame.withValues(alpha: 0.12),
                ),
                boxShadow: context.shadows.low,
              ),
              child: MushafVerseText(
                ayah: ayah,
                palette: palette,
                fontSize: quranSize.sp * 0.85,
                height: 2,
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
