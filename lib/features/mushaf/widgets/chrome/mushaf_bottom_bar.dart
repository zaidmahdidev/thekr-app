import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_bar_button.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_page_scrubber.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Bottom bar of the reader: the page scrubber over the reading tools, in
/// thumb reach. From the start side, most used first: listen, tafsir,
/// tasmee, display mode, auto-scroll, settings.
class MushafBottomBar extends StatelessWidget {
  const MushafBottomBar({
    super.key,
    required this.palette,
    required this.onPlay,
    required this.onTafsir,
    required this.onTasmee,
    required this.onDisplayMode,
    required this.onAutoScroll,
    required this.onSettings,
    this.listMode = false,
  });

  final MushafPalette palette;
  final VoidCallback onPlay;
  final VoidCallback onTafsir;
  final VoidCallback onTasmee;
  final VoidCallback onDisplayMode;
  final VoidCallback onAutoScroll;
  final VoidCallback onSettings;

  /// The reader shows verses with tafsir; the mode button offers the Mushaf.
  final bool listMode;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.insets.sm),
          child: MushafPageScrubber(palette: palette),
        ),
        Material(
          color: palette.brand,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(context.corners.xl),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MushafBarButton(
                    icon: HugeIcons.strokeRoundedHeadphones,
                    tooltip: context.l10n.qListen,
                    color: palette.onBrand,
                    onTap: onPlay,
                  ),
                  MushafBarButton(
                    icon: HugeIcons.strokeRoundedBookOpen01,
                    tooltip: context.l10n.qTafsir,
                    color: palette.onBrand,
                    onTap: onTafsir,
                  ),
                  MushafBarButton(
                    icon: HugeIcons.strokeRoundedMic01,
                    tooltip: context.l10n.qRecite,
                    color: palette.onBrand,
                    onTap: onTasmee,
                  ),
                  MushafBarButton(
                    icon: listMode
                        ? HugeIcons.strokeRoundedBookOpen02
                        : HugeIcons.strokeRoundedLeftToRightListBullet,
                    tooltip: listMode ? context.l10n.qMushafView : context.l10n.qVersesWithTafsir,
                    color: palette.onBrand,
                    onTap: onDisplayMode,
                  ),
                  MushafBarButton(
                    icon: HugeIcons.strokeRoundedArrowDownDouble,
                    tooltip: context.l10n.qAutoScroll,
                    color: palette.onBrand,
                    onTap: onAutoScroll,
                  ),
                  MushafBarButton(
                    icon: HugeIcons.strokeRoundedSettings01,
                    tooltip: context.l10n.qReadingSettings,
                    color: palette.onBrand,
                    onTap: onSettings,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
