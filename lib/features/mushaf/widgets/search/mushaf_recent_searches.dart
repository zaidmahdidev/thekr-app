import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// The last searches as chips: tap to search again, × to forget one, and
/// «مسح» to forget them all.
class MushafRecentSearches extends StatelessWidget {
  const MushafRecentSearches({
    super.key,
    required this.items,
    required this.palette,
    required this.onSelect,
    required this.onRemove,
    required this.onClear,
  });

  final List<String> items;
  final MushafPalette palette;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onRemove;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.rc360);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.qRecentSearches,
                style: context.textStyles.titleSmall?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: onClear,
              style: TextButton.styleFrom(
                foregroundColor: palette.brand,
                visualDensity: VisualDensity.compact,
              ),
              child: Text(context.l10n.qClear),
            ),
          ],
        ),
        SizedBox(height: context.insets.sm),
        Wrap(
          spacing: context.insets.sm,
          runSpacing: context.insets.sm,
          children: [
            for (final q in items)
              Material(
                key: ValueKey(q),
                color: palette.card,
                borderRadius: radius,
                child: InkWell(
                  onTap: () => onSelect(q),
                  borderRadius: radius,
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: context.insets.md - 4.w,
                      end: 4.w,
                      top: 4.h,
                      bottom: 4.h,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIcon(
                          HugeIcons.strokeRoundedClock01,
                          size: 15.sp,
                          color: palette.inkMuted,
                        ),
                        SizedBox(width: 6.w),
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 200.w),
                          child: Text(
                            q,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.bodyMedium?.copyWith(
                              color: palette.ink,
                            ),
                          ),
                        ),
                        InkResponse(
                          onTap: () => onRemove(q),
                          radius: 16.r,
                          child: Padding(
                            padding: EdgeInsets.all(6.w),
                            child: AppIcon(
                              HugeIcons.strokeRoundedCancel01,
                              size: 13.sp,
                              color: palette.inkMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
