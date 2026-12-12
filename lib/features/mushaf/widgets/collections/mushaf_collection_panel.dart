import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_collection.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_collections_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_bookmark_glyph.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_collection_format.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_confirm_dialog.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_new_collection_dialog.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_saved_ayah_card.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_swipe_background.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_button.dart';
import 'package:thekr_app/features/mushaf/screens/mushaf_tafsir_screen.dart';
import 'package:thekr_app/features/mushaf/widgets/ayah_sheet/mushaf_ayah_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_collection_chips.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_note_editor.dart';

/// The open collection in the drawer: its header and actions, the sort
/// toggle, selection mode («تحديد»), and its verses: a tap goes to the
/// verse, a long press opens its options (as everywhere), a swipe deletes
/// it (with undo).
class MushafCollectionPanel extends ConsumerStatefulWidget {
  const MushafCollectionPanel({
    super.key,
    required this.collectionId,
    required this.palette,
    required this.onJump,
    required this.onUndoable,
  });

  final String collectionId;
  final MushafPalette palette;
  final ValueChanged<int> onJump;

  /// Shows the drawer's undo banner for a deletion.
  final void Function(String message, VoidCallback undo) onUndoable;

  @override
  ConsumerState<MushafCollectionPanel> createState() =>
      _MushafCollectionPanelState();
}

class _MushafCollectionPanelState extends ConsumerState<MushafCollectionPanel> {
  static const _sortKey = 'mushaf.collectionsSortMushaf';

  late bool _byMushaf;
  bool _selecting = false;
  final Set<int> _selected = {};

  @override
  void initState() {
    super.initState();
    _byMushaf = CacheHelper.getData(key: _sortKey) == true;
  }

  @override
  void didUpdateWidget(MushafCollectionPanel old) {
    super.didUpdateWidget(old);
    if (old.collectionId != widget.collectionId) _exitSelection();
  }

  MushafCollectionsNotifier get _notifier =>
      ref.read(mushafCollectionsProvider.notifier);

  void _exitSelection() {
    _selecting = false;
    _selected.clear();
  }

  void _setSort(bool byMushaf) {
    if (byMushaf == _byMushaf) return;
    setState(() => _byMushaf = byMushaf);
    CacheHelper.saveData(key: _sortKey, value: byMushaf);
  }

  void _remove(MushafCollection c, List<int> uqs) {
    final removed = _notifier.removeEntries(c.id, uqs);
    if (removed.isEmpty) return;
    final what = removed.length == 1
        ? 'حُذفت آية'
        : 'حُذفت ${MushafCollectionFormat.ayahCount(removed.length)}';
    widget.onUndoable(
      '$what من «${c.name}»',
      () => _notifier.restore(c.id, removed),
    );
  }

  /// The verse's options, as after a long press in the Mushaf. «التفسير»
  /// opens the tafsir over the drawer; coming back from it goes to the
  /// verse the user stopped at.
  void _options(int uq) => showMushafAyahSheet(
    context,
    ayahUqs: [uq],
    hooks: MushafAyahSheetHooks(
      collections: (uqs) => MushafCollectionChips(ayahUqs: uqs),
      onNote: (context, uq) => showMushafNoteEditor(context, uq),
      onTafsir: (sheetContext, uq) async {
        Navigator.of(sheetContext).pop();
        final last = await openMushafTafsir(context, uq);
        if (mounted && last != null) widget.onJump(last);
      },
    ),
  );

  Future<void> _deleteCollection(MushafCollection c) async {
    final n = c.entries.length;
    final ok = await showMushafConfirm(
      context,
      title: 'حذف «${c.name}»؟',
      message: n == 0
          ? 'التصنيف فارغ، وسيُحذف.'
          : 'يضم التصنيف ${MushafCollectionFormat.ayahCount(n)}، وستُحذف معه وتزول ألوانها من الصفحات.',
      confirmLabel: 'حذف',
    );
    if (!ok || !mounted) return;
    final removed = _notifier.delete(c.id);
    if (removed == null) return;
    widget.onUndoable(
      'حُذف التصنيف «${c.name}»',
      () => _notifier.restoreCollection(removed),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final c = ref.watch(
      mushafCollectionsProvider.select(
        (list) => list.where((x) => x.id == widget.collectionId).firstOrNull,
      ),
    );
    if (c == null) return const SizedBox.shrink();
    final notes = ref.watch(mushafNotesProvider);

    final entries = [...c.entries]
      ..sort(
        (a, b) => _byMushaf
            ? a.ayahUq.compareTo(b.ayahUq)
            : b.addedAt.compareTo(a.addedAt),
      );
    // Drop selections of verses removed meanwhile (undo, another screen).
    _selected.retainAll(entries.map((e) => e.ayahUq));
    final single = c.kind == MushafCollectionKind.single;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(context, c),
        if (!single && entries.isNotEmpty) _toolbar(context, c, entries),
        Expanded(
          child: entries.isEmpty
              ? _empty(context, c)
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    context.insets.md,
                    context.insets.sm,
                    context.insets.md,
                    90.h,
                  ),
                  itemCount: entries.length + (single ? 1 : 0),
                  separatorBuilder: (_, _) =>
                      SizedBox(height: context.insets.sm),
                  itemBuilder: (context, i) {
                    if (single && i == entries.length) {
                      return _singleHint(context);
                    }
                    final e = entries[i];
                    final card = MushafSavedAyahCard(
                      ayahUq: e.ayahUq,
                      color: c.color,
                      palette: palette,
                      addedAt: e.addedAt,
                      hasNote: notes.containsKey(e.ayahUq),
                      maxLines: single ? 5 : 3,
                      selecting: _selecting,
                      selected: _selected.contains(e.ayahUq),
                      onTap: () {
                        if (_selecting) {
                          setState(() {
                            if (!_selected.remove(e.ayahUq)) {
                              _selected.add(e.ayahUq);
                            }
                          });
                        } else {
                          widget.onJump(e.ayahUq);
                        }
                      },
                      onLongPress: _selecting ? null : () => _options(e.ayahUq),
                    );
                    if (_selecting) return card;
                    return Dismissible(
                      key: ValueKey('${c.id}:${e.ayahUq}'),
                      direction: DismissDirection.endToStart,
                      background: MushafSwipeBackground(
                        label: 'حذف',
                        palette: palette,
                      ),
                      onDismissed: (_) => _remove(c, [e.ayahUq]),
                      child: card,
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _header(BuildContext context, MushafCollection c) {
    final palette = widget.palette;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: context.insets.md,
        end: 4.w,
        top: context.insets.sm,
      ),
      child: Row(
        children: [
          MushafBookmarkGlyph(color: c.color, size: 26.sp),
          SizedBox(width: context.insets.sm + 2.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.titleMedium?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  c.kind == MushafCollectionKind.single
                      ? 'فردي · موضع واحد'
                      : 'متعدد · ${MushafCollectionFormat.ayahCount(c.entries.length)}',
                  style: context.textStyles.labelSmall?.copyWith(
                    color: palette.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'تعديل التصنيف',
            onPressed: () {
              showNewCollectionDialog(context, editing: c);
            },
            icon: AppIcon(
              HugeIcons.strokeRoundedPencilEdit01,
              size: 20.sp,
              color: palette.ink,
            ),
          ),
          IconButton(
            tooltip: 'حذف التصنيف',
            onPressed: () => _deleteCollection(c),
            icon: AppIcon(
              HugeIcons.strokeRoundedDelete02,
              size: 20.sp,
              color: context.colors.error,
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolbar(
    BuildContext context,
    MushafCollection c,
    List<MushafCollectionEntry> entries,
  ) {
    final palette = widget.palette;
    final label = context.textStyles.labelSmall?.copyWith(
      fontWeight: FontWeight.w600,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.insets.md,
        context.insets.sm,
        context.insets.md,
        0,
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: _selecting
            ? Row(
                key: const ValueKey('selecting'),
                children: [
                  TextButton(
                    onPressed: () => setState(_exitSelection),
                    child: Text(
                      'إلغاء',
                      style: label?.copyWith(color: palette.inkMuted),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        if (_selected.length == entries.length) {
                          _selected.clear();
                        } else {
                          _selected.addAll(entries.map((e) => e.ayahUq));
                        }
                      });
                    },
                    child: Text(
                      _selected.length == entries.length
                          ? 'إلغاء الكل'
                          : 'تحديد الكل',
                      style: label?.copyWith(color: palette.brand),
                    ),
                  ),
                  const Spacer(),
                  MushafButton(
                    // In a row: as wide as its label.
                    expand: false,
                    label: 'حذف (${AppDigits.of(_selected.length)})',
                    onPressed: _selected.isEmpty
                        ? null
                        : () {
                            final uqs = _selected.toList();
                            setState(_exitSelection);
                            _remove(c, uqs);
                          },
                    icon: HugeIcons.strokeRoundedMinusSign,
                  ),
                ],
              )
            : Row(
                key: const ValueKey('normal'),
                children: [
                  _sortSegment(context, 'التاريخ', !_byMushaf, false),
                  SizedBox(width: 4.w),
                  _sortSegment(context, 'المصحف', _byMushaf, true),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () {
                      setState(() => _selecting = true);
                    },
                    icon: AppIcon(
                      HugeIcons.strokeRoundedTaskDone01,
                      size: 15.sp,
                      color: palette.brand,
                    ),
                    label: Text(
                      'تحديد',
                      style: label?.copyWith(color: palette.brand),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _sortSegment(
    BuildContext context,
    String text,
    bool active,
    bool byMushaf,
  ) {
    final palette = widget.palette;
    return GestureDetector(
      onTap: () => _setSort(byMushaf),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: active ? palette.brand : palette.card,
          borderRadius: BorderRadius.circular(context.corners.xl),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(
              byMushaf
                  ? HugeIcons.strokeRoundedQuran01
                  : HugeIcons.strokeRoundedClock01,
              size: 12.sp,
              color: active ? palette.onBrand : palette.inkMuted,
            ),
            SizedBox(width: 4.w),
            Text(
              text,
              style: context.textStyles.labelSmall?.copyWith(
                color: active ? palette.onBrand : palette.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _singleHint(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: context.insets.sm),
    child: Text(
      'علامة فردية: تنتقل إلى أي آية تضيفها إليها، فتبقى دائماً حيث وصلت.',
      textAlign: TextAlign.center,
      style: context.textStyles.labelSmall?.copyWith(
        color: widget.palette.inkMuted,
        height: 1.6,
      ),
    ),
  );

  Widget _empty(BuildContext context, MushafCollection c) {
    final palette = widget.palette;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.insets.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MushafBookmarkGlyph(
              color: c.color.withValues(alpha: 0.5),
              size: 44.sp,
              filled: false,
            ),
            SizedBox(height: context.insets.md),
            Text(
              c.kind == MushafCollectionKind.single
                  ? 'لم تضع العلامة بعد'
                  : 'لا آيات في «${c.name}» بعد',
              textAlign: TextAlign.center,
              style: context.textStyles.titleSmall?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'اضغط مطوّلاً على آية في الصفحة، ثم اختر «${c.name}».',
              textAlign: TextAlign.center,
              style: context.textStyles.bodySmall?.copyWith(
                color: palette.inkMuted,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
