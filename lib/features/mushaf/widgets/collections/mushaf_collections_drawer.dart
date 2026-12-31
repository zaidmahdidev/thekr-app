import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_collection.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_collections_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_bookmark_glyph.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_collection_format.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_collection_panel.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_drawer_tab_card.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_last_read_panel.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_new_collection_dialog.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_notes_panel.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_undo_banner.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_khatma_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/khatma/mushaf_khatma_panel.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_mistakes_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/mistakes/mushaf_mistakes_panel.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Slides the bookmarks drawer in from the right edge over a dimmed page.
Future<void> showMushafCollections(BuildContext context) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.commonClose,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (_, _, _) => const MushafCollectionsDrawer(),
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
  );
}

/// The drawer: "آخر قراءة", notes and the user's collections as a row of
/// cards (collections can be reordered with a long press), and the panel of
/// the selected card below.
class MushafCollectionsDrawer extends ConsumerStatefulWidget {
  const MushafCollectionsDrawer({super.key});

  @override
  ConsumerState<MushafCollectionsDrawer> createState() =>
      _MushafCollectionsDrawerState();
}

class _MushafCollectionsDrawerState
    extends ConsumerState<MushafCollectionsDrawer> {
  static const _tabKey = 'mushaf.drawerTab';
  static const _lastTab = '_last';
  static const _notesTab = '_notes';
  static const _mistakesTab = '_mistakes';
  static const _khatmaTab = '_khatma';

  late String _tab;
  ({String message, VoidCallback undo, int id})? _undo;
  Timer? _undoTimer;

  @override
  void initState() {
    super.initState();
    final saved = CacheHelper.getData(key: _tabKey);
    _tab = saved is String ? saved : _lastTab;
  }

  @override
  void dispose() {
    _undoTimer?.cancel();
    super.dispose();
  }

  void _select(String tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
    CacheHelper.saveData(key: _tabKey, value: tab);
  }

  void _jump(int uq) {
    mushafGoToAyah(ref, uq);
    Navigator.of(context).pop();
  }

  Future<void> _create() async {
    final created = await showNewCollectionDialog(context);
    if (created != null && mounted) _select(created.id);
  }

  /// Shows the undo banner for a few seconds; a newer deletion replaces it.
  void _showUndo(String message, VoidCallback undo) {
    _undoTimer?.cancel();
    final id = DateTime.now().microsecondsSinceEpoch;
    setState(() => _undo = (message: message, undo: undo, id: id));
    _undoTimer = Timer(const Duration(seconds: 6), _hideUndo);
  }

  void _hideUndo() {
    _undoTimer?.cancel();
    if (mounted && _undo != null) setState(() => _undo = null);
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final all = ref.watch(mushafCollectionsProvider);
    // «آخر قراءة» has its own tab, first; the rest are the user's.
    final collections = [
      for (final c in all)
        if (c.id != MushafCollectionsNotifier.lastReadId) c,
    ];
    final notesCount = ref.watch(mushafNotesProvider.select((n) => n.length));
    final size = MediaQuery.sizeOf(context);
    final width = math.min(size.width * 0.86, 420.0);
    // A deleted collection falls back to "آخر قراءة".
    final tab =
        (_tab == _lastTab ||
            _tab == _notesTab ||
            _tab == _mistakesTab ||
            _tab == _khatmaTab ||
            collections.any((c) => c.id == _tab))
        ? _tab
        : _lastTab;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: width,
          height: double.infinity,
          child: Material(
            color: palette.surface,
            elevation: 12,
            shadowColor: Colors.black.withValues(alpha: 0.35),
            borderRadius: BorderRadius.horizontal(
              left: Radius.circular(context.corners.xl),
            ),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              left: false,
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _topRow(context, palette, collections.length),
                      _cards(context, palette, collections, notesCount, tab),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: palette.ink.withValues(alpha: 0.06),
                      ),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, a) => FadeTransition(
                            opacity: a,
                            child: SlideTransition(
                              position: Tween(
                                begin: const Offset(0, 0.03),
                                end: Offset.zero,
                              ).animate(a),
                              child: child,
                            ),
                          ),
                          child: KeyedSubtree(
                            key: ValueKey(tab),
                            child: _panel(palette, tab),
                          ),
                        ),
                      ),
                    ],
                  ),
                  PositionedDirectional(
                    start: context.insets.md,
                    end: context.insets.md,
                    bottom: context.insets.md,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      transitionBuilder: (child, a) => FadeTransition(
                        opacity: a,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.4),
                            end: Offset.zero,
                          ).animate(a),
                          child: child,
                        ),
                      ),
                      child: _undo == null
                          ? const SizedBox.shrink()
                          : MushafUndoBanner(
                              key: ValueKey(_undo!.id),
                              message: _undo!.message,
                              palette: palette,
                              onUndo: () {
                                _undo?.undo();
                                _hideUndo();
                              },
                              onDismiss: _hideUndo,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _panel(MushafPalette palette, String tab) {
    switch (tab) {
      case _lastTab:
        return MushafLastReadPanel(
          palette: palette,
          onJump: _jump,
          onCreate: _create,
        );
      case _khatmaTab:
        return MushafKhatmaPanel(
          palette: palette,
          onReadPage: (page) {
            final first = MushafEngine.firstAyahOfPage(page);
            if (first != null) {
              _jump(first.uq);
            } else {
              mushafGoToPage(ref, page);
              Navigator.of(context).pop();
            }
          },
        );
      case _notesTab:
        return MushafNotesPanel(
          palette: palette,
          onJump: _jump,
          onUndoable: _showUndo,
        );
      case _mistakesTab:
        return MushafMistakesPanel(
          palette: palette,
          onJump: _jump,
          onUndoable: _showUndo,
        );
      default:
        return MushafCollectionPanel(
          collectionId: tab,
          palette: palette,
          onJump: _jump,
          onUndoable: _showUndo,
        );
    }
  }

  Widget _topRow(BuildContext context, MushafPalette palette, int count) {
    // A quick swipe toward the edge on the header closes the drawer.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0) > 300) Navigator.of(context).maybePop();
      },
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: 4.w, end: 4.w, top: 4.h),
        child: Row(
          children: [
            IconButton(
              tooltip: context.l10n.qBack,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: AppIcon(
                HugeIcons.strokeRoundedArrowLeft01,
                size: 22.sp,
                color: palette.ink,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.qBookmarks,
                    style: context.textStyles.titleMedium?.copyWith(
                      color: palette.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    count == 0
                        ? context.l10n.qYourCollectionsAndNotes
                        : '${AppDigits.of(count)} ${count <= 10 && count > 2 ? 'تصنيفات' : 'تصنيف'}',
                    style: context.textStyles.labelSmall?.copyWith(
                      color: palette.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: context.l10n.qNewCollection,
              onPressed: _create,
              icon: AppIcon(
                HugeIcons.strokeRoundedBookmarkAdd02,
                size: 22.sp,
                color: palette.brand,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cards(
    BuildContext context,
    MushafPalette palette,
    List<MushafCollection> collections,
    int notesCount,
    String tab,
  ) {
    final mark = ref
        .watch(mushafCollectionsProvider)
        .where((c) => c.id == MushafCollectionsNotifier.lastReadId)
        .firstOrNull
        ?.entries
        .firstOrNull
        ?.ayahUq;
    final lastUq = mark ?? MushafReaderNotifier.lastAyah;
    final khatmaCount = ref
        .watch(mushafKhatmaProvider)
        .where((k) => !k.finished)
        .length;
    final page = ref.watch(mushafReaderProvider.select((s) => s.page));
    final mistakesCount = ref.watch(
      mushafMistakesProvider.select((m) => m.length),
    );

    return SizedBox(
      height: 104.h,
      child: ReorderableListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          horizontal: context.insets.md,
          vertical: context.insets.sm,
        ),
        // The list's padding does not reach its header and footer, so they
        // get the same side margin here.
        header: Padding(
          padding: EdgeInsetsDirectional.only(start: context.insets.md),
          child: Row(
            children: [
              MushafDrawerTabCard(
                leading: AppIcon(
                  HugeIcons.strokeRoundedBookOpen01,
                  size: 22.sp,
                  color: palette.brand,
                ),
                title: context.l10n.qLastRead,
                subtitle: lastUq == null
                    ? MushafCollectionFormat.page(page)
                    : _lastReadSubtitle(lastUq, page),
                color: palette.brand,
                selected: tab == _lastTab,
                palette: palette,
                onTap: () => _select(_lastTab),
              ),
              MushafDrawerTabCard(
                leading: AppIcon(
                  HugeIcons.strokeRoundedQuran01,
                  size: 22.sp,
                  color: palette.brand,
                ),
                title: context.l10n.qKhatmas,
                subtitle: khatmaCount == 0
                    ? context.l10n.qStartAKhatma
                    : '${AppDigits.of(khatmaCount)} ${khatmaCount == 1 ? 'ختمة' : 'ختمات'}',
                color: palette.brand,
                selected: tab == _khatmaTab,
                palette: palette,
                onTap: () => _select(_khatmaTab),
              ),
              MushafDrawerTabCard(
                leading: AppIcon(
                  HugeIcons.strokeRoundedNote01,
                  size: 22.sp,
                  color: palette.accent,
                ),
                title: context.l10n.qNotes,
                subtitle: notesCount == 0
                    ? context.l10n.qNoNotes
                    : '${AppDigits.of(notesCount)} ${notesCount <= 10 && notesCount > 2 ? 'ملاحظات' : 'ملاحظة'}',
                color: palette.accent,
                selected: tab == _notesTab,
                palette: palette,
                onTap: () => _select(_notesTab),
              ),
              MushafDrawerTabCard(
                leading: AppIcon(
                  HugeIcons.strokeRoundedPencil,
                  size: 22.sp,
                  color: palette.inkMuted,
                ),
                title: context.l10n.qMistakes,
                subtitle: mistakesCount == 0
                    ? context.l10n.qNoMistakes
                    : '${AppDigits.of(mistakesCount)} ${mistakesCount <= 10 && mistakesCount > 2 ? 'مواضع' : 'موضع'}',
                color: palette.inkMuted,
                selected: tab == _mistakesTab,
                palette: palette,
                onTap: () => _select(_mistakesTab),
              ),
            ],
          ),
        ),
        footer: Padding(
          padding: EdgeInsetsDirectional.only(end: context.insets.md),
          child: _addCard(context, palette),
        ),
        itemCount: collections.length,
        // Indices skip «آخر قراءة», which stays first in the store.
        onReorderItem: (o, n) =>
            ref.read(mushafCollectionsProvider.notifier).reorder(o + 1, n + 1),
        proxyDecorator: (child, _, animation) => AnimatedBuilder(
          animation: animation,
          builder: (_, child) => Transform.scale(
            scale: 1 + 0.06 * Curves.easeOut.transform(animation.value),
            child: Material(color: Colors.transparent, child: child),
          ),
          child: child,
        ),
        itemBuilder: (context, i) {
          final c = collections[i];
          return MushafDrawerTabCard(
            key: ValueKey(c.id),
            leading: MushafBookmarkGlyph(color: c.color, size: 22.sp),
            title: c.name,
            subtitle: c.kind == MushafCollectionKind.single
                ? (c.entries.isEmpty ? context.l10n.collectionKindSingle : _singleSubtitle(c))
                : MushafCollectionFormat.ayahCount(c.entries.length),
            color: c.color,
            selected: tab == c.id,
            palette: palette,
            onTap: () => _select(c.id),
          );
        },
      ),
    );
  }

  String _lastReadSubtitle(int uq, int page) {
    final ayah = MushafEngine.ayah(uq);
    return ayah == null
        ? MushafCollectionFormat.page(page)
        : MushafCollectionFormat.verseRef(ayah);
  }

  String _singleSubtitle(MushafCollection c) {
    final ayah = MushafEngine.ayah(c.entries.first.ayahUq);
    return ayah == null ? context.l10n.collectionKindSingle : MushafCollectionFormat.verseRef(ayah);
  }

  Widget _addCard(BuildContext context, MushafPalette palette) {
    final radius = BorderRadius.circular(context.corners.lg);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: radius,
        onTap: _create,
        child: Container(
          width: 72.w,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: palette.brand.withValues(alpha: 0.4)),
            color: palette.brand.withValues(alpha: 0.05),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(
                HugeIcons.strokeRoundedAdd01,
                size: 22.sp,
                color: palette.brand,
              ),
              SizedBox(height: 4.h),
              Text(
                context.l10n.commonNew,
                style: context.textStyles.labelMedium?.copyWith(
                  color: palette.brand,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
