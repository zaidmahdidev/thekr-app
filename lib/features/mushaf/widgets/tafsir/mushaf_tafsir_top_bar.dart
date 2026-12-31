import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// The tafsir reader's top bar, quiet like the page under it: back, the
/// surah and where the verse is, the verse's options (the same sheet as a
/// long press in the Mushaf) and the text size.
class MushafTafsirTopBar extends StatelessWidget {
  const MushafTafsirTopBar({
    super.key,
    required this.palette,
    required this.title,
    required this.subtitle,
    required this.onBack,
    required this.onFonts,
    required this.onOptions,
  });

  final MushafPalette palette;
  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final VoidCallback onFonts;
  final VoidCallback onOptions;

  @override
  Widget build(BuildContext context) {
    Widget round(AppIconData icon, String tip, VoidCallback onTap) {
      return IconButton(
        tooltip: tip,
        onPressed: onTap,
        style: IconButton.styleFrom(backgroundColor: palette.card),
        icon: AppIcon(icon, size: 20.sp, color: palette.ink),
      );
    }

    return Material(
      color: palette.surface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.insets.sm,
            vertical: 6.h,
          ),
          child: Row(
            children: [
              // Drawn pointing left; AppIcon mirrors it in RTL, so it points
              // right, back toward where reading came from.
              round(
                HugeIcons.strokeRoundedArrowLeft01,
                context.l10n.qBackToTheMushaf,
                onBack,
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Column(
                    key: ValueKey('$title$subtitle'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: context.textStyles.titleMedium?.copyWith(
                          color: palette.ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: context.textStyles.labelSmall?.copyWith(
                          color: palette.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              round(
                HugeIcons.strokeRoundedMoreHorizontal,
                context.l10n.qVerseOptions,
                onOptions,
              ),
              SizedBox(width: 4.w),
              round(HugeIcons.strokeRoundedTextFont, context.l10n.fontSize, onFonts),
            ],
          ),
        ),
      ),
    );
  }
}
