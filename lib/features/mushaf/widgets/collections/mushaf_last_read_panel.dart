import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_collection.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_collections_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_collections_empty.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_saved_ayah_card.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// "آخر قراءة": the page on screen, the last verse the user worked with,
/// and every single-position mark ("وصلت هنا") at a glance.
class MushafLastReadPanel extends ConsumerWidget {
  const MushafLastReadPanel({
    super.key,
    required this.palette,
    required this.onJump,
    required this.onCreate,
  });

  final MushafPalette palette;
  final ValueChanged<int> onJump;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(mushafReaderProvider.select((s) => s.page));
    final collections = ref.watch(mushafCollectionsProvider);
    final notes = ref.watch(mushafNotesProvider);
    final mark = collections
        .where((c) => c.id == MushafCollectionsNotifier.lastReadId)
        .firstOrNull
        ?.entries
        .firstOrNull
        ?.ayahUq;
    final singles = [
      for (final c in collections)
        if (c.id != MushafCollectionsNotifier.lastReadId &&
            c.kind == MushafCollectionKind.single &&
            c.entries.isNotEmpty)
          c,
    ];
    final surah = MushafEngine.surah(MushafEngine.surahOfPage(page));

    return ListView(
      padding: EdgeInsets.fromLTRB(
        context.insets.md,
        context.insets.md,
        context.insets.md,
        90.h,
      ),
      children: [
        _section(context, context.l10n.qYouAreNowAt),
        Material(
          color: palette.brand,
          borderRadius: BorderRadius.circular(context.corners.lg),
          child: InkWell(
            borderRadius: BorderRadius.circular(context.corners.lg),
            // Already there: just reveal the page.
            onTap: () => Navigator.of(context).maybePop(),
            child: Padding(
              padding: EdgeInsets.all(context.insets.md),
              child: Row(
                children: [
                  AppIcon(
                    HugeIcons.strokeRoundedBookOpen01,
                    size: 26.sp,
                    color: palette.onBrand,
                  ),
                  SizedBox(width: context.insets.sm + 4.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          surah == null
                              ? context.l10n.pageNumber(AppDigits.of(page))
                              : context.l10n.surahTitle(surah.displayName),
                          style: context.textStyles.titleSmall?.copyWith(
                            color: palette.onBrand,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          context.l10n.pageJuz(AppDigits.of(page), AppDigits.of(MushafEngine.juzOfPage(page))),
                          style: context.textStyles.labelSmall?.copyWith(
                            color: palette.onBrand.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Progress through the Mushaf, as a quiet ring.
                  SizedBox(
                    width: 34.w,
                    height: 34.w,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: page / MushafEngine.pageCount,
                          strokeWidth: 3,
                          color: palette.accent,
                          backgroundColor: palette.onBrand.withValues(
                            alpha: 0.2,
                          ),
                        ),
                        Text(
                          '${AppDigits.of((page * 100 / MushafEngine.pageCount).round())}%',
                          style: context.textStyles.labelSmall?.copyWith(
                            color: palette.onBrand,
                            fontSize: 9.sp,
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
        SizedBox(height: context.insets.md),
        _section(context, context.l10n.qLastRead),
        if (mark != null)
          MushafSavedAyahCard(
            ayahUq: mark,
            color: MushafCollectionColors.green.color,
            palette: palette,
            hasNote: notes.containsKey(mark),
            maxLines: 4,
            onTap: () => onJump(mark),
          )
        else
          Text(
            context.l10n.lastReadHint,
            style: context.textStyles.bodyMedium?.copyWith(
              color: palette.inkMuted,
              height: 1.6,
            ),
          ),
        if (singles.isNotEmpty) ...[
          SizedBox(height: context.insets.md),
          _section(context, context.l10n.qYourPlaces),
          for (final c in singles) ...[
            _singleLabel(context, c),
            MushafSavedAyahCard(
              ayahUq: c.entries.first.ayahUq,
              color: c.color,
              palette: palette,
              addedAt: c.entries.first.addedAt,
              hasNote: notes.containsKey(c.entries.first.ayahUq),
              maxLines: 2,
              onTap: () => onJump(c.entries.first.ayahUq),
            ),
            SizedBox(height: context.insets.sm),
          ],
        ],
        if (collections.isEmpty) ...[
          SizedBox(height: context.insets.lg),
          MushafCollectionsEmpty(palette: palette, onCreate: onCreate),
        ],
      ],
    );
  }

  Widget _section(BuildContext context, String title) => Padding(
    padding: EdgeInsets.only(bottom: context.insets.sm),
    child: Text(
      title,
      style: context.textStyles.labelLarge?.copyWith(
        color: palette.inkMuted,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _singleLabel(BuildContext context, MushafCollection c) => Padding(
    padding: EdgeInsets.only(bottom: 4.h),
    child: Row(
      children: [
        Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(color: c.color, shape: BoxShape.circle),
        ),
        SizedBox(width: 6.w),
        Text(
          c.name,
          style: context.textStyles.labelMedium?.copyWith(
            color: palette.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
