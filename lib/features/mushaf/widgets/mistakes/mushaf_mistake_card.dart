import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_mistake.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/verse/mushaf_verse_text.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// A verse with mistakes in the list: the verse with its pencil marks,
/// where it is, what went wrong in it and any notes.
class MushafMistakeCard extends StatelessWidget {
  const MushafMistakeCard({
    super.key,
    required this.ayahUq,
    required this.mistakes,
    required this.palette,
    required this.onTap,
  });

  final int ayahUq;

  /// The verse's marked words, in reading order.
  final List<MushafMistake> mistakes;
  final MushafPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ayah = MushafEngine.ayah(ayahUq);
    if (ayah == null) return const SizedBox.shrink();
    final surah = MushafEngine.surah(ayah.surah)?.plainName ?? '';
    final radius = BorderRadius.circular(context.corners.lg);
    final notes = [
      for (final m in mistakes)
        if (m.note.isNotEmpty) m,
    ];

    return Material(
      color: palette.card,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(context.insets.sm + 4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MushafVerseText(
                ayah: ayah,
                palette: palette,
                fontSize: 22.sp,
                alignment: WrapAlignment.start,
                height: 2,
                alwaysShowMistakes: true,
              ),
              SizedBox(height: 6.h),
              Wrap(
                spacing: 6.w,
                runSpacing: 4.h,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    context.l10n.surahAyahPage(surah, AppDigits.of(ayah.number), AppDigits.of(ayah.page)),
                    style: context.textStyles.labelSmall?.copyWith(
                      color: palette.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  for (final m in mistakes)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: palette.ink.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(context.corners.xl),
                      ),
                      child: Text(
                        m.count > 1
                            ? '${m.kind.title} ×${AppDigits.of(m.count)}'
                            : m.kind.title,
                        style: context.textStyles.labelSmall?.copyWith(
                          color: palette.inkMuted,
                        ),
                      ),
                    ),
                ],
              ),
              for (final m in notes) ...[
                SizedBox(height: 4.h),
                Text(
                  m.note,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: palette.inkMuted,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
