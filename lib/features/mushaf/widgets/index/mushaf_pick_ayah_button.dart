import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// «اختر آية»: opens the verse picker of a surah; turns into a close button
/// while the picker is open.
class MushafPickAyahButton extends StatelessWidget {
  const MushafPickAyahButton({
    super.key,
    required this.open,
    required this.palette,
    required this.onTap,
  });

  final bool open;
  final MushafPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = 38.w;
    return Tooltip(
      message: open ? context.l10n.commonClose : context.l10n.qChooseAVerse,
      child: Semantics(
        button: true,
        label: open ? context.l10n.qCloseTheVerseList : context.l10n.qChooseAVerse,
        child: InkResponse(
          onTap: onTap,
          radius: size * 0.7,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: open
                  ? palette.brand
                  : palette.brand.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) => RotationTransition(
                  turns: Tween(begin: 0.75, end: 1.0).animate(animation),
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: AppIcon(
                  open
                      ? HugeIcons.strokeRoundedCancel01
                      : HugeIcons.strokeRoundedSent,
                  key: ValueKey(open),
                  size: 18.sp,
                  color: open ? palette.onBrand : palette.brand,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
