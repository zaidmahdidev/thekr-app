import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tafsir_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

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
  });

  final MushafPalette palette;
  final List<MushafTafsirSource> books;
  final String? selectedId;
  final ValueChanged<String> onBook;
  final VoidCallback onLibrary;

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
                    onTap: () => onBook(b.id),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'مكتبة التفاسير',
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

class _Tab extends StatelessWidget {
  const _Tab({
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final MushafPalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              label,
              style: context.textStyles.labelLarge?.copyWith(
                color: selected ? palette.brand : palette.inkMuted,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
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
