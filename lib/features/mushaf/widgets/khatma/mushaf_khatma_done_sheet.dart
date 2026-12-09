import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/router/app_router.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/azkar/data/azkar_model.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_khatma_planner.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_khatma.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/khatma/mushaf_khatma_format.dart';
import 'package:thekr_app/features/mushaf/widgets/khatma/mushaf_new_khatma_sheet.dart';

/// Shown when a khatma is read through: congratulations, how long it took,
/// the khatm supplication (from the app's adhkar), and a new khatma.
Future<void> showKhatmaDone(BuildContext context, MushafKhatma khatma) {
  return showMushafModal<void>(context, builder: (_) => _Done(khatma: khatma));
}

class _Done extends ConsumerWidget {
  const _Done({required this.khatma});

  final MushafKhatma khatma;

  static const _duaKey = 'دعاء ختم القران';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final end = khatma.finishedAt ?? DateTime.now();
    final took =
        MushafKhatmaPlanner.dateOnly(end).difference(khatma.startDate).inDays +
        1;
    final dua = azkarList[_duaKey];

    return MushafSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 72.w,
              height: 72.w,
              decoration: BoxDecoration(
                color: palette.brand.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: AppIcon(
                  HugeIcons.strokeRoundedQuran01,
                  size: 36.sp,
                  color: palette.brand,
                ),
              ),
            ),
          ),
          SizedBox(height: context.insets.md),
          Text(
            'ختمت «${khatma.name}»',
            textAlign: TextAlign.center,
            style: context.textStyles.titleLarge?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'تقبّل الله منك، في ${MushafKhatmaFormat.days(took)}',
            textAlign: TextAlign.center,
            style: context.textStyles.bodyMedium?.copyWith(
              color: palette.inkMuted,
            ),
          ),
          SizedBox(height: context.insets.lg),
          if (dua != null)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.brand,
                side: BorderSide(color: palette.brand.withValues(alpha: 0.5)),
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.corners.lg),
                ),
              ),
              onPressed: () {
                final router = context.router;
                Navigator.of(context).pop();
                router.push(
                  AzkarListRoute(
                    azkarList: List<Map<String, String>>.from(dua),
                    type: _duaKey,
                  ),
                );
              },
              icon: AppIcon(
                HugeIcons.strokeRoundedDua,
                size: 18.sp,
                color: palette.brand,
              ),
              label: const Text('دعاء ختم القرآن'),
            ),
          SizedBox(height: context.insets.sm),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: palette.brand,
              foregroundColor: palette.onBrand,
              padding: EdgeInsets.symmetric(vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.corners.lg),
              ),
            ),
            onPressed: () {
              final navigator = Navigator.of(context);
              navigator.pop();
              showNewKhatmaSheet(navigator.context);
            },
            child: const Text('ابدأ ختمة جديدة'),
          ),
        ],
      ),
    );
  }
}
