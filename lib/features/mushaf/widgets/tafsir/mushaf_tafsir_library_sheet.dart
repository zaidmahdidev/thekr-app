import 'package:flutter/material.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/core/widgets/toast_utils.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tafsir_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tafsir_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// The tafsir library: "كتبي" (books on the device: show/hide, drag to set
/// their order) and "تحميل" (books to download, with progress).
Future<void> showMushafTafsirLibrary(BuildContext context) {
  return showMushafModal<void>(context, builder: (_) => const _LibrarySheet());
}

class _LibrarySheet extends ConsumerStatefulWidget {
  const _LibrarySheet();

  @override
  ConsumerState<_LibrarySheet> createState() => _LibrarySheetState();
}

class _LibrarySheetState extends ConsumerState<_LibrarySheet> {
  bool _downloads = false;

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final sources = ref.watch(mushafTafsirSourcesProvider);
    final shelf = ref.watch(mushafShelfProvider);
    final mine = sources.where((s) => s.isDownloaded).toList()
      ..sort((a, b) {
        // Shelf books first, in shelf order; then the rest.
        final ia = shelf.indexOf(a.id);
        final ib = shelf.indexOf(b.id);
        if (ia == -1 && ib == -1) return 0;
        if (ia == -1) return 1;
        if (ib == -1) return -1;
        return ia.compareTo(ib);
      });
    final available = sources.where((s) => !s.isDownloaded).toList();

    return MushafSheet(
      fill: true,
      padded: false,
      title: context.l10n.qTafsirLibrary,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(context.insets.md),
            child: Row(
              children: [
                Expanded(
                  child: _Tab(
                    palette: palette,
                    title: context.l10n.myBooks(AppDigits.of(mine.length)),
                    icon: HugeIcons.strokeRoundedLibrary,
                    selected: !_downloads,
                    onTap: () => setState(() => _downloads = false),
                  ),
                ),
                SizedBox(width: context.insets.sm),
                Expanded(
                  child: _Tab(
                    palette: palette,
                    title: context.l10n.downloadTab(AppDigits.of(available.length)),
                    icon: HugeIcons.strokeRoundedDownload04,
                    selected: _downloads,
                    onTap: () => setState(() => _downloads = true),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _downloads
                  ? _Downloads(
                      key: const ValueKey('downloads'),
                      palette: palette,
                      books: available,
                    )
                  : _MyBooks(
                      key: const ValueKey('mine'),
                      palette: palette,
                      books: mine,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.palette,
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final MushafPalette palette;
  final String title;
  final AppIconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? palette.onBrand : palette.ink;
    return Material(
      color: selected ? palette.brand : palette.card,
      borderRadius: BorderRadius.circular(context.corners.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(context.corners.lg),
        onTap: () {
          onTap();
        },
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(icon, size: 18.sp, color: color),
              SizedBox(width: 6.w),
              Text(
                title,
                style: context.textStyles.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MyBooks extends ConsumerWidget {
  const _MyBooks({super.key, required this.palette, required this.books});

  final MushafPalette palette;
  final List<MushafTafsirSource> books;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shelf = ref.watch(mushafShelfProvider);
    final notifier = ref.read(mushafShelfProvider.notifier);
    final on = books.where((b) => shelf.contains(b.id)).toList();
    final off = books.where((b) => !shelf.contains(b.id)).toList();

    return CustomScrollView(
      slivers: [
        _Hint(
          palette: palette,
          text: context.l10n.qShownBooksAppearUnderEach,
        ),
        SliverReorderableList(
          itemCount: on.length,
          onReorderItem: (a, b) {
            // Indexes here count only the shown books; [b] is already the
            // final position.
            notifier.reorder(shelf.indexOf(on[a].id), shelf.indexOf(on[b].id));
          },
          itemBuilder: (context, i) => _BookRow(
            key: ValueKey(on[i].id),
            palette: palette,
            book: on[i],
            shown: true,
            order: i + 1,
            dragHandle: ReorderableDragStartListener(
              index: i,
              child: Padding(
                padding: EdgeInsets.all(8.w),
                child: AppIcon(
                  HugeIcons.strokeRoundedDragDropVertical,
                  size: 20.sp,
                  color: palette.inkMuted,
                ),
              ),
            ),
            onToggle: () => notifier.toggle(on[i].id),
          ),
        ),
        if (off.isNotEmpty) _Hint(palette: palette, text: context.l10n.qHidden),
        SliverList.list(
          children: [
            for (final b in off)
              _BookRow(
                key: ValueKey(b.id),
                palette: palette,
                book: b,
                shown: false,
                onToggle: () => notifier.toggle(b.id),
              ),
          ],
        ),
        SliverToBoxAdapter(child: SizedBox(height: context.insets.lg)),
      ],
    );
  }
}

class _Downloads extends ConsumerWidget {
  const _Downloads({super.key, required this.palette, required this.books});

  final MushafPalette palette;
  final List<MushafTafsirSource> books;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(mushafTafsirDownloadsProvider);
    if (books.isEmpty) {
      return Center(
        child: Text(
          context.l10n.qAllTafsirsAreDownloadedOn,
          style: context.textStyles.bodyMedium?.copyWith(
            color: palette.inkMuted,
          ),
        ),
      );
    }
    return ListView(
      padding: EdgeInsets.only(bottom: context.insets.lg),
      children: [
        for (final b in books)
          _BookRow(
            key: ValueKey(b.id),
            palette: palette,
            book: b,
            shown: false,
            progress: progress[b.id],
            onDownload: progress.containsKey(b.id)
                ? null
                : () async {
                    final ok = await downloadMushafTafsir(
                      ProviderScope.containerOf(context, listen: false),
                      b,
                    );
                    showToast(
                      text: ok
                          ? context.l10n.tafsirAdded(b.name)
                          : context.l10n.qDownloadFailedCheckYourConnection,
                      state: ok ? ToastStates.SUCCESS : ToastStates.ERROR,
                    );
                  },
          ),
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.palette, required this.text});

  final MushafPalette palette;
  final String text;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.insets.md,
          context.insets.sm,
          context.insets.md,
          6.h,
        ),
        child: Text(
          text,
          style: context.textStyles.labelMedium?.copyWith(
            color: palette.inkMuted,
          ),
        ),
      ),
    );
  }
}

class _BookRow extends StatelessWidget {
  const _BookRow({
    super.key,
    required this.palette,
    required this.book,
    required this.shown,
    this.order,
    this.dragHandle,
    this.onToggle,
    this.onDownload,
    this.progress,
  });

  final MushafPalette palette;
  final MushafTafsirSource book;
  final bool shown;
  final int? order;
  final Widget? dragHandle;
  final VoidCallback? onToggle;
  final VoidCallback? onDownload;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.insets.md,
        vertical: 4.h,
      ),
      child: Material(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.lg),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.insets.sm,
            vertical: 8.h,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  ?dragHandle,
                  if (order != null)
                    Container(
                      width: 24.w,
                      height: 24.w,
                      margin: EdgeInsetsDirectional.only(end: 8.w),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: palette.brand,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        AppDigits.of(order!),
                        style: context.textStyles.labelSmall?.copyWith(
                          color: palette.onBrand,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.name,
                          style: context.textStyles.titleSmall?.copyWith(
                            color: palette.ink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (book.book.isNotEmpty && book.book != book.name)
                          Text(
                            book.book,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.labelSmall?.copyWith(
                              color: palette.inkMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (onToggle != null)
                    IconButton(
                      tooltip: shown ? context.l10n.qHide : context.l10n.qShow,
                      onPressed: () {
                        onToggle!();
                      },
                      icon: AppIcon(
                        shown
                            ? HugeIcons.strokeRoundedView
                            : HugeIcons.strokeRoundedViewOff,
                        color: shown ? palette.brand : palette.inkMuted,
                      ),
                    ),
                  if (book.isDownloaded == false)
                    IconButton(
                      tooltip: context.l10n.qDownload,
                      onPressed: onDownload,
                      icon: progress != null
                          ? SizedBox.square(
                              dimension: 20.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                value: progress == 0 ? null : progress,
                                color: palette.brand,
                              ),
                            )
                          : AppIcon(
                              HugeIcons.strokeRoundedDownload04,
                              color: palette.brand,
                            ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
