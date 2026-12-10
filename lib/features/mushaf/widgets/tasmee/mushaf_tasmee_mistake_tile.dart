import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_tasmee_models.dart';

/// Colour of each mistake kind, from the reader palette.
Color mushafTasmeeKindColor(MushafPalette p, MushafTasmeeMistakeKind kind) =>
    switch (kind) {
      MushafTasmeeMistakeKind.pronunciation => p.mistake.withValues(alpha: 1),
      MushafTasmeeMistakeKind.tashkeel => p.accent,
      MushafTasmeeMistakeKind.tajweed => p.brand,
    };

/// One mistake of the result: the word, what went wrong, its kind and its
/// verse. A tap shows the verse on the page.
class MushafTasmeeMistakeTile extends StatelessWidget {
  const MushafTasmeeMistakeTile({
    super.key,
    required this.palette,
    required this.mistake,
    required this.onTap,
  });

  final MushafPalette palette;
  final MushafTasmeeMistake mistake;

  /// Null when the verse is not known.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = mushafTasmeeKindColor(palette, mistake.kind);
    final surah = mistake.surah == null
        ? null
        : MushafEngine.surah(mistake.surah!);
    final where = surah == null || mistake.ayah == null
        ? null
        : '${surah.plainName} · ${AppDigits.of(mistake.ayah!)}';
    final radius = BorderRadius.circular(context.corners.lg);

    return Material(
      color: palette.card,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            context.insets.md,
            8.h,
            context.insets.sm,
            8.h,
          ),
          child: Row(
            children: [
              Container(
                width: 4.w,
                height: 40.h,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(context.corners.sm),
                ),
              ),
              SizedBox(width: context.insets.sm),
              if (mistake.word.isNotEmpty) ...[
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 110.w),
                  child: Text(
                    mistake.word,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: MushafAssets.hafsFont,
                      package: MushafAssets.package,
                      fontSize: 20.sp,
                      height: 1.6,
                      color: palette.ink,
                    ),
                  ),
                ),
                SizedBox(width: context.insets.sm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mistake.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.labelLarge?.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 1.h,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(
                              context.corners.sm,
                            ),
                          ),
                          child: Text(
                            mistake.kind.title,
                            style: context.textStyles.labelSmall?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (where != null) ...[
                          SizedBox(width: 6.w),
                          Flexible(
                            child: Text(
                              where,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textStyles.labelSmall?.copyWith(
                                color: palette.inkMuted,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                AppIcon(
                  HugeIcons.strokeRoundedArrowRight01,
                  size: 18.sp,
                  color: palette.inkMuted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
