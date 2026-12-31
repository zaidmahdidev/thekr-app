import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/quran_text.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_search_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_ayah_picker_panel.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_pick_ayah_button.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_star_number.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// A surah in the index: number in the star, calligraphic name, verse count
/// and page, place of revelation, and the «اختر آية» button that unfolds
/// the verse picker right under the row.
class MushafSurahTile extends StatelessWidget {
  const MushafSurahTile({
    super.key,
    required this.surah,
    required this.palette,
    required this.current,
    required this.expanded,
    required this.onTap,
    required this.onToggleAyahs,
    required this.onAyah,
  });

  final MushafSurah surah;
  final MushafPalette palette;

  /// The surah the reader is in.
  final bool current;

  /// The verse picker is open.
  final bool expanded;
  final VoidCallback onTap;
  final VoidCallback onToggleAyahs;
  final ValueChanged<MushafAyah> onAyah;

  /// Height of a closed row including its gap, so the list can open
  /// already scrolled to the current surah.
  static double get extent => 78.h;
  static double get _gap => 6.h;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.lg);
    final highlighted = current || expanded;

    return Padding(
      padding: EdgeInsets.only(bottom: _gap),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: current
              ? palette.brand.withValues(alpha: 0.09)
              : expanded
              ? palette.card
              : Colors.transparent,
          borderRadius: radius,
          border: Border.all(
            color: current
                ? palette.brand.withValues(alpha: 0.35)
                : highlighted
                ? palette.inkMuted.withValues(alpha: 0.12)
                : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: SizedBox(
                height: extent - _gap - 2,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.insets.sm),
                  child: Row(
                    children: [
                      MushafStarNumber(
                        number: surah.number,
                        palette: palette,
                        filled: current,
                      ),
                      SizedBox(width: context.insets.sm + 4.w),
                      Expanded(child: _titleBlock(context)),
                      Tooltip(
                        message: surah.isMeccan ? context.l10n.qMeccan : context.l10n.qMedinan,
                        child: AppIcon(
                          surah.isMeccan
                              ? HugeIcons.strokeRoundedKaaba01
                              : HugeIcons.strokeRoundedMosque01,
                          size: 20.sp,
                          color: palette.inkMuted,
                        ),
                      ),
                      SizedBox(width: context.insets.sm),
                      MushafPickAyahButton(
                        open: expanded,
                        palette: palette,
                        onTap: onToggleAyahs,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: expanded
                  ? Padding(
                      padding: EdgeInsets.fromLTRB(
                        context.insets.sm,
                        0,
                        context.insets.sm,
                        context.insets.sm,
                      ),
                      child: MushafAyahPickerPanel(
                        surah: surah,
                        palette: palette,
                        onAyah: onAyah,
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }

  Widget _titleBlock(BuildContext context) {
    final title = MushafSearchText.surahTitle(surah);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // The surah-name font draws surah N's calligraphy for the text "N";
        // the semantics give screen readers the real name.
        Semantics(
          label: context.l10n.surahTitle(title),
          excludeSemantics: true,
          child: Text(
            '${surah.number}',
            maxLines: 1,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: MushafAssets.surahNameFont,
              package: MushafAssets.package,
              fontSize: 26.sp,
              height: 1.25,
              color: current ? palette.brand : palette.ink,
            ),
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          context.l10n.surahMeta(
            QuranText.digits(surah.ayahCount),
            QuranText.digits(surah.startPage),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textStyles.labelSmall?.copyWith(
            color: palette.inkMuted,
          ),
        ),
      ],
    );
  }
}
