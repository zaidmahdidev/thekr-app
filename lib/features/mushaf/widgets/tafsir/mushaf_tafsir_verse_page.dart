import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tafsir_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_card.dart';
import 'package:thekr_app/features/mushaf/widgets/verse/mushaf_verse_text.dart';

/// One verse in the tafsir reader: the verse on top, then each book on the
/// user's shelf, in order.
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
    final books = ref.watch(mushafShelfSourcesProvider);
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
          padding: EdgeInsets.all(context.insets.md),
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
        if (books.isEmpty)
          _EmptyShelf(palette: palette, onOpenLibrary: onOpenLibrary)
        else
          for (final book in books)
            MushafTafsirCard(
              key: ValueKey(book.id),
              palette: palette,
              source: book,
              ayah: ayah,
            ),
        SizedBox(height: context.insets.sm),
        Center(
          child: Text(
            'اسحب يميناً أو يساراً للتنقل بين الآيات',
            style: context.textStyles.labelSmall?.copyWith(
              color: palette.inkMuted,
            ),
          ),
        ),
        SizedBox(height: 4.h),
        Center(
          child: Text(
            'صفحة ${AppDigits.of(ayah.page)}',
            style: context.textStyles.labelSmall?.copyWith(
              color: palette.inkMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyShelf extends StatelessWidget {
  const _EmptyShelf({required this.palette, required this.onOpenLibrary});

  final MushafPalette palette;
  final VoidCallback onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.insets.lg),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.lg),
      ),
      child: Column(
        children: [
          AppIcon(
            HugeIcons.strokeRoundedLibrary,
            size: 36.sp,
            color: palette.brand,
          ),
          SizedBox(height: context.insets.sm),
          Text(
            'لم تختر أي تفسير بعد',
            style: context.textStyles.titleSmall?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: context.insets.sm),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: palette.brand,
              foregroundColor: palette.onBrand,
            ),
            onPressed: onOpenLibrary,
            child: const Text('مكتبة التفاسير'),
          ),
        ],
      ),
    );
  }
}
