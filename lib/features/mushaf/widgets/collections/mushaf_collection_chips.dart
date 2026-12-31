import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_collection.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_collections_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_collection_chip.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_new_collection_dialog.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Horizontal row of the user's collections for the verse sheet: a chip is
/// filled when the verse(s) are in it, a tap adds/removes them, and the last
/// chip creates a new collection and adds the verses to it.
class MushafCollectionChips extends ConsumerWidget {
  const MushafCollectionChips({super.key, required this.ayahUqs});

  final List<int> ayahUqs;

  bool _active(MushafCollection c) {
    if (ayahUqs.isEmpty) return false;
    if (c.kind == MushafCollectionKind.single) {
      return c.contains(ayahUqs.first);
    }
    // Filled when any verse is in it: a tap then clears them (see toggle).
    return ayahUqs.any(c.contains);
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    // Read before the await: the sheet holding this row may close meanwhile.
    final notifier = ref.read(mushafCollectionsProvider.notifier);
    final created = await showNewCollectionDialog(context);
    if (created == null || ayahUqs.isEmpty) return;
    notifier.toggle(created.id, ayahUqs);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final collections = ref.watch(mushafCollectionsProvider);

    return SizedBox(
      height: 40.h,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: context.insets.md),
        children: [
          for (final c in collections)
            Padding(
              padding: EdgeInsetsDirectional.only(end: context.insets.sm),
              child: Center(
                child: MushafCollectionChip(
                  key: ValueKey(c.id),
                  name: c.name,
                  color: c.color,
                  active: _active(c),
                  palette: palette,
                  onTap: () {
                    ref
                        .read(mushafCollectionsProvider.notifier)
                        .toggle(c.id, ayahUqs);
                  },
                ),
              ),
            ),
          Center(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _create(context, ref),
                borderRadius: BorderRadius.circular(context.corners.xl),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(context.corners.xl),
                    border: Border.all(
                      color: palette.brand.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(
                        HugeIcons.strokeRoundedAdd01,
                        size: 16.sp,
                        color: palette.brand,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        context.l10n.qNewCollection,
                        style: context.textStyles.labelLarge?.copyWith(
                          color: palette.brand,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
