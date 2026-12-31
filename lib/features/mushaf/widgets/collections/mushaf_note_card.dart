import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_collection.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_collection_format.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// A note in the drawer: the verse reference and opening, the note excerpt
/// and when it was last edited.
class MushafNoteCard extends StatelessWidget {
  const MushafNoteCard({
    super.key,
    required this.note,
    required this.palette,
    required this.onTap,
    required this.onEdit,
  });

  final MushafNote note;
  final MushafPalette palette;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final ayah = MushafEngine.ayah(note.ayahUq);
    final radius = BorderRadius.circular(context.corners.lg);
    return Material(
      color: palette.card,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: context.insets.sm + 4.w,
            end: 2.w,
            top: context.insets.sm,
            bottom: context.insets.sm + 2.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 3.w,
                    height: 16.h,
                    decoration: BoxDecoration(
                      color: palette.accent,
                      borderRadius: BorderRadius.circular(context.corners.sm),
                    ),
                  ),
                  SizedBox(width: context.insets.sm),
                  Expanded(
                    child: Text(
                      ayah == null
                          ? ''
                          : '${MushafCollectionFormat.verseRef(ayah)}  ·  ${MushafCollectionFormat.page(ayah.page)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.labelMedium?.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    MushafCollectionFormat.day(note.updatedAt),
                    style: context.textStyles.labelSmall?.copyWith(
                      color: palette.inkMuted,
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.qEditNote,
                    visualDensity: VisualDensity.compact,
                    onPressed: onEdit,
                    icon: AppIcon(
                      HugeIcons.strokeRoundedPencilEdit01,
                      size: 18.sp,
                      color: palette.inkMuted,
                    ),
                  ),
                ],
              ),
              if (ayah != null)
                Padding(
                  padding: EdgeInsetsDirectional.only(end: context.insets.sm),
                  child: Text(
                    ayah.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: MushafAssets.hafsFont,
                      package: MushafAssets.package,
                      fontSize: 15.sp,
                      height: 1.8,
                      color: palette.inkMuted,
                    ),
                  ),
                ),
              SizedBox(height: 4.h),
              Padding(
                padding: EdgeInsetsDirectional.only(end: context.insets.sm),
                child: Text(
                  note.text,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: palette.ink,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
