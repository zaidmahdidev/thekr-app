import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tafsir_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_card.dart';
import 'package:thekr_app/features/mushaf/widgets/verse/mushaf_verse_text.dart';

/// One verse in the tafsir reader: the verse as in the Mushaf, a row of
/// tabs for the books (the chosen one stays chosen from verse to verse, «＋»
/// opens the library), and that one book's tafsir.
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

    return ListView(
      padding: EdgeInsets.fromLTRB(
        context.insets.md,
        context.insets.md,
        context.insets.md,
        context.insets.lg,
      ),
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.insets.md,
            vertical: context.insets.sm,
          ),
          decoration: BoxDecoration(
            color: palette.page,
            borderRadius: BorderRadius.circular(context.corners.lg),
            border: Border.all(color: palette.frame.withValues(alpha: 0.2)),
          ),
          child: MushafVerseText(
            ayah: ayah,
            palette: palette,
            fontSize: quranSize.sp * 0.85,
            height: 2,
          ),
        ),
        SizedBox(height: context.insets.md),
        // The books, as tabs.
        SizedBox(
          height: 38.h,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final b in books)
                Padding(
                  padding: EdgeInsetsDirectional.only(end: context.insets.sm),
                  child: _BookTab(
                    palette: palette,
                    label: b.name,
                    selected: b.id == book?.id,
                    onTap: () => setMushafTafsirReaderBook(ref, b.id),
                  ),
                ),
              _BookTab(
                palette: palette,
                label: 'المكتبة',
                icon: HugeIcons.strokeRoundedAdd01,
                selected: false,
                onTap: onOpenLibrary,
              ),
            ],
          ),
        ),
        SizedBox(height: context.insets.sm),
        if (book != null)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: MushafTafsirCard(
              key: ValueKey(book.id),
              palette: palette,
              source: book,
              ayah: ayah,
            ),
          ),
      ],
    );
  }
}

class _BookTab extends StatelessWidget {
  const _BookTab({
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final MushafPalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final AppIconData? icon;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.xl);
    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? palette.brand : palette.card,
          borderRadius: radius,
          border: icon == null
              ? null
              : Border.all(color: palette.brand.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              AppIcon(icon!, size: 16.sp, color: palette.brand),
              SizedBox(width: 4.w),
            ],
            Text(
              label,
              style: context.textStyles.labelLarge?.copyWith(
                color: selected
                    ? palette.onBrand
                    : icon != null
                    ? palette.brand
                    : palette.ink,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
