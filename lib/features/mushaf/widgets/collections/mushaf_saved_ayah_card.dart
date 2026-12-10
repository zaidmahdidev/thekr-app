import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_collection_format.dart';

/// A saved verse in the drawer: number badge, the verse in the Quran font,
/// its surah and page, and when it was added. In selection mode the badge
/// turns into a check.
class MushafSavedAyahCard extends StatelessWidget {
  const MushafSavedAyahCard({
    super.key,
    required this.ayahUq,
    required this.color,
    required this.palette,
    required this.onTap,
    this.addedAt,
    this.onLongPress,
    this.selecting = false,
    this.selected = false,
    this.hasNote = false,
    this.maxLines = 3,
  });

  final int ayahUq;

  /// Collection colour, for the badge and the selection.
  final Color color;
  final MushafPalette palette;
  final VoidCallback onTap;
  final DateTime? addedAt;
  final VoidCallback? onLongPress;
  final bool selecting;
  final bool selected;
  final bool hasNote;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final ayah = MushafEngine.ayah(ayahUq);
    final radius = BorderRadius.circular(context.corners.lg);
    final muted = context.textStyles.labelSmall?.copyWith(
      color: palette.inkMuted,
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: selected ? color.withValues(alpha: 0.12) : palette.card,
        borderRadius: radius,
        border: Border.all(
          color: selected ? color : palette.ink.withValues(alpha: 0.04),
          width: selected ? 1.4 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: EdgeInsets.all(context.insets.sm + 4.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, a) =>
                      ScaleTransition(scale: a, child: child),
                  child: selecting
                      ? _check(context)
                      : _badge(context, ayah?.number),
                ),
                SizedBox(width: context.insets.sm + 4.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        ayah?.text ?? '…',
                        maxLines: maxLines,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: MushafAssets.hafsFont,
                          package: MushafAssets.package,
                          fontSize: 17.sp,
                          height: 1.85,
                          color: palette.ink,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Row(
                        children: [
                          Expanded(
                            child: ayah == null
                                ? const SizedBox.shrink()
                                : Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text:
                                              MushafCollectionFormat.surahLine(
                                                ayah,
                                              ),
                                          style: TextStyle(
                                            color: palette.ink,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        TextSpan(
                                          text:
                                              '  ·  ${MushafCollectionFormat.page(ayah.page)}',
                                        ),
                                      ],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: muted,
                                  ),
                          ),
                          if (hasNote) ...[
                            SizedBox(width: 6.w),
                            AppIcon(
                              HugeIcons.strokeRoundedNote01,
                              size: 14.sp,
                              color: palette.accent,
                            ),
                          ],
                          if (addedAt != null)
                            Padding(
                              padding: EdgeInsetsDirectional.only(start: 6.w),
                              child: Text(
                                MushafCollectionFormat.stamp(addedAt!),
                                style: muted,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _badge(BuildContext context, int? number) => Container(
    key: const ValueKey('badge'),
    width: 30.w,
    height: 30.w,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.16),
      shape: BoxShape.circle,
      border: Border.all(color: color.withValues(alpha: 0.6)),
    ),
    child: FittedBox(
      child: Padding(
        padding: EdgeInsets.all(3.w),
        child: Text(
          number == null ? '' : AppDigits.of(number),
          style: context.textStyles.labelMedium?.copyWith(
            color: palette.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
  );

  Widget _check(BuildContext context) => AnimatedContainer(
    key: const ValueKey('check'),
    duration: const Duration(milliseconds: 180),
    width: 30.w,
    height: 30.w,
    decoration: BoxDecoration(
      color: selected ? color : Colors.transparent,
      shape: BoxShape.circle,
      border: Border.all(
        color: selected ? color : palette.inkMuted,
        width: 1.6,
      ),
    ),
    child: selected
        ? AppIcon(
            HugeIcons.strokeRoundedTick02,
            size: 16.sp,
            color: palette.onBrand,
            strokeWidth: 2.4,
          )
        : null,
  );
}
