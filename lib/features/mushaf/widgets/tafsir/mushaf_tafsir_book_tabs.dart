import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tafsir_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// The books on the shelf as underlined tabs, and the library at the end.
/// Pinned under the verse, so another book is a tap away even deep in a
/// long tafsir.
class MushafTafsirBookTabs extends StatelessWidget {
  const MushafTafsirBookTabs({
    super.key,
    required this.palette,
    required this.books,
    required this.selectedId,
    required this.onBook,
    required this.onLibrary,
    this.empty = const {},
  });

  final MushafPalette palette;
  final List<MushafTafsirSource> books;
  final String? selectedId;
  final ValueChanged<String> onBook;
  final VoidCallback onLibrary;

  /// Books with nothing on this verse (as-Siraj when no word in it needs
  /// explaining): their tabs are faded, so the reader knows before tapping.
  final Set<String> empty;

  static double get height => 48.h;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(
          bottom: BorderSide(color: palette.frame.withValues(alpha: 0.14)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: context.insets.sm),
              children: [
                for (final b in books)
                  _Tab(
                    palette: palette,
                    label: b.name,
                    selected: b.id == selectedId,
                    empty: empty.contains(b.id),
                    onTap: () => onBook(b.id),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: context.l10n.qTafsirLibrary,
            onPressed: onLibrary,
            icon: AppIcon(
              HugeIcons.strokeRoundedLibrary,
              size: 20.sp,
              color: palette.brand,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatefulWidget {
  const _Tab({
    required this.palette,
    required this.label,
    required this.selected,
    required this.empty,
    required this.onTap,
  });

  final MushafPalette palette;
  final String label;
  final bool selected;
  final bool empty;
  final VoidCallback onTap;

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  @override
  void initState() {
    super.initState();
    if (widget.selected) _reveal(animate: false);
  }

  @override
  void didUpdateWidget(_Tab old) {
    super.didUpdateWidget(old);
    if (widget.selected && !old.selected) _reveal(animate: true);
  }

  /// The chosen tab is always in view, even far along a long shelf.
  void _reveal({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // The tabs' own strip only: Scrollable.ensureVisible would also move
      // every scrollable around it, the verses' pager among them, and pull
      // a page in the middle of a swipe.
      final strip = Scrollable.maybeOf(context)?.position;
      final tab = context.findRenderObject();
      if (strip == null || tab == null) return;
      strip.ensureVisible(
        tab,
        alignment: 0.5,
        duration: animate ? const Duration(milliseconds: 260) : Duration.zero,
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final selected = widget.selected;
    return InkWell(
      onTap: widget.onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: widget.empty && !selected ? 0.45 : 1,
              child: Text(
                widget.label,
                style: context.textStyles.labelLarge?.copyWith(
                  color: selected ? palette.brand : palette.inkMuted,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ),
            SizedBox(height: 8.h),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              height: 3.h,
              width: selected ? 28.w : 0,
              decoration: BoxDecoration(
                color: palette.brand,
                borderRadius: BorderRadius.circular(context.corners.sm),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
