import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tafsir_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_library_sheet.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Which tafsir list mode shows under each verse: the books on the device,
/// none, or the library to get more.
Future<void> showMushafListTafsirPicker(BuildContext context) {
  return showMushafModal<void>(context, builder: (_) => const _Picker());
}

class _Picker extends ConsumerWidget {
  const _Picker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final current = ref.watch(mushafListTafsirProvider);
    final books = [
      for (final s in ref.watch(mushafTafsirSourcesProvider))
        if (s.isDownloaded) s,
    ];

    Widget option({
      required String title,
      required bool selected,
      required VoidCallback onTap,
      AppIconData? icon,
    }) {
      return Padding(
        padding: EdgeInsets.only(bottom: 6.h),
        child: Material(
          color: selected ? palette.brand.withValues(alpha: 0.1) : palette.card,
          borderRadius: BorderRadius.circular(context.corners.lg),
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.corners.lg),
              side: selected
                  ? BorderSide(color: palette.brand.withValues(alpha: 0.5))
                  : BorderSide.none,
            ),
            onTap: onTap,
            leading: AppIcon(
              icon ?? HugeIcons.strokeRoundedBookOpen01,
              color: selected ? palette.brand : palette.inkMuted,
            ),
            title: Text(
              title,
              style: context.textStyles.titleSmall?.copyWith(
                color: palette.ink,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            trailing: selected
                ? AppIcon(
                    HugeIcons.strokeRoundedCheckmarkCircle02,
                    color: palette.brand,
                  )
                : null,
          ),
        ),
      );
    }

    return MushafSheet(
      title: context.l10n.qTafsirUnderTheVerses,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final b in books)
            option(
              title: b.name,
              selected: current?.id == b.id,
              onTap: () {
                setMushafListTafsir(ref, b.id);
                Navigator.of(context).pop();
              },
            ),
          option(
            title: context.l10n.qNoTafsir,
            icon: HugeIcons.strokeRoundedViewOff,
            selected: current == null,
            onTap: () {
              setMushafListTafsir(ref, mushafListTafsirOff);
              Navigator.of(context).pop();
            },
          ),
          SizedBox(height: context.insets.sm),
          TextButton.icon(
            onPressed: () {
              final navigator = Navigator.of(context);
              navigator.pop();
              showMushafTafsirLibrary(navigator.context);
            },
            icon: AppIcon(
              HugeIcons.strokeRoundedDownload04,
              size: 18.sp,
              color: palette.brand,
            ),
            label: Text(
              context.l10n.qOtherTafsirsFromTheLibrary,
              style: context.textStyles.labelLarge?.copyWith(
                color: palette.brand,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
