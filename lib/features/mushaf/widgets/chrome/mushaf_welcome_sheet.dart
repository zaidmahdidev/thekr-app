import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_legacy_migration.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';

const _shownKey = 'mushaf.welcomeShown';

/// Shows, once, what the new reader brings, and where the previous
/// reader's bookmarks went, so the update explains itself.
Future<void> showMushafWelcomeOnce(BuildContext context) async {
  if (CacheHelper.getData(key: _shownKey) == true) return;
  await CacheHelper.saveData(key: _shownKey, value: true);
  if (!context.mounted) return;
  await showMushafModal<void>(context, builder: (_) => const _Welcome());
}

class _Welcome extends ConsumerWidget {
  const _Welcome();

  static const _features = <(AppIconData, String)>[
    (
      HugeIcons.strokeRoundedQuran01,
      'صفحات مصحف المدينة بألوان التجويد، وخمسة ألوان للصفحة',
    ),
    (
      HugeIcons.strokeRoundedHeadphones,
      'الاستماع إلى ١٩ قارئًا مع التكرار وتحميل السور',
    ),
    (
      HugeIcons.strokeRoundedBookOpen01,
      'التفسير ومعاني الكلمات والبحث في الآيات',
    ),
    (HugeIcons.strokeRoundedMic01, 'التسميع: اقرأ من حفظك ويُصحَّح لك'),
    (HugeIcons.strokeRoundedBookmark02, 'العلامات والملاحظات، وتُحفظ مع حسابك'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final moved = MushafLegacyMigration.movedCount;

    return MushafSheet(
      title: 'المصحف الجديد',
      subtitle: 'تحديث يجمع لك القراءة والاستماع والتفسير في مكان واحد',
      footer: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: palette.brand,
          foregroundColor: palette.onBrand,
          padding: EdgeInsets.symmetric(vertical: 12.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.corners.lg),
          ),
        ),
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('ابدأ القراءة'),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (icon, text) in _features)
            _Line(palette: palette, icon: icon, text: text),
          if (moved > 0) ...[
            SizedBox(height: context.insets.sm),
            Container(
              padding: EdgeInsets.all(context.insets.md),
              decoration: BoxDecoration(
                color: palette.brand.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(context.corners.lg),
              ),
              child: Text(
                moved == 1
                    ? 'نقلنا علامتك من القارئ السابق إلى «العلامات» أعلى '
                          'الصفحة.'
                    : 'نقلنا علاماتك (${AppDigits.of(moved)}) من القارئ '
                          'السابق إلى «العلامات» أعلى الصفحة، مقسّمة حسب ألوانها.',
                style: context.textStyles.bodyMedium?.copyWith(
                  color: palette.ink,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.palette, required this.icon, required this.text});

  final MushafPalette palette;
  final AppIconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        children: [
          AppIcon(icon, size: 20.sp, color: palette.brand),
          SizedBox(width: context.insets.md),
          Expanded(
            child: Text(
              text,
              style: context.textStyles.bodyMedium?.copyWith(
                color: palette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
