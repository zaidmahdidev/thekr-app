import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tasmee_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tasmee_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_confirm_dialog.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_action_button.dart';

/// The offline model: ready (with a way to remove it), downloading (with
/// its progress), or not downloaded yet (with its size and a download
/// button).
class MushafTasmeeModelTile extends ConsumerWidget {
  const MushafTasmeeModelTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final status = ref.watch(
      mushafTasmeeSessionProvider.select((s) => s.status),
    );
    final notifier = ref.read(mushafTasmeeSessionProvider.notifier);
    final size = AppDigits.of(MushafTasmeeEngine.modelSizeMb);
    final correct = palette.correct.withValues(alpha: 1);

    final Widget body;
    if (status.downloadingModel) {
      final pct = AppDigits.of((status.downloadProgress * 100).round());
      body = Column(
        key: const ValueKey('downloading'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'جارٍ تنزيل النموذج…',
                  style: context.textStyles.labelLarge?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$pct%',
                style: context.textStyles.labelLarge?.copyWith(
                  color: palette.brand,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: context.insets.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(context.corners.sm),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: status.downloadProgress),
              duration: const Duration(milliseconds: 300),
              builder: (_, v, _) => LinearProgressIndicator(
                value: v <= 0 ? null : v,
                minHeight: 6.h,
                color: palette.brand,
                backgroundColor: palette.brand.withValues(alpha: 0.15),
              ),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'يمكنك إغلاق هذه النافذة، يستمر التنزيل',
            style: context.textStyles.labelSmall?.copyWith(
              color: palette.inkMuted,
            ),
          ),
        ],
      );
    } else if (status.modelReady) {
      body = Row(
        key: const ValueKey('ready'),
        children: [
          AppIcon(
            HugeIcons.strokeRoundedCheckmarkCircle02,
            size: 22.sp,
            color: correct,
          ),
          SizedBox(width: context.insets.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'النموذج جاهز',
                  style: context.textStyles.labelLarge?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'التسميع يعمل دون إنترنت · نحو $size ميغابايت',
                  style: context.textStyles.labelSmall?.copyWith(
                    color: palette.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          MushafTasmeeActionButton(
            palette: palette,
            label: 'حذف',
            icon: HugeIcons.strokeRoundedDelete02,
            style: MushafTasmeeActionStyle.plain,
            onTap: status.busy
                ? null
                : () async {
                    final ok = await showMushafConfirm(
                      context,
                      title: 'حذف نموذج التسميع؟',
                      message:
                          'يُحرَّر نحو $size ميغابايت، وتحتاج إلى تنزيله مجددًا قبل التسميع القادم.',
                      confirmLabel: 'حذف',
                    );
                    if (ok) await notifier.deleteModel();
                  },
          ),
        ],
      );
    } else {
      body = Column(
        key: const ValueKey('missing'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'يُنزَّل النموذج مرة واحدة (نحو $size ميغابايت)، ثم يعمل التسميع دون إنترنت.',
            style: context.textStyles.labelMedium?.copyWith(
              color: palette.inkMuted,
            ),
          ),
          if (status.error.isNotEmpty) ...[
            SizedBox(height: 6.h),
            Text(
              status.error,
              style: context.textStyles.labelSmall?.copyWith(
                color: palette.mistake.withValues(alpha: 1),
              ),
            ),
          ],
          SizedBox(height: context.insets.sm),
          MushafTasmeeActionButton(
            palette: palette,
            label: 'تنزيل النموذج',
            icon: HugeIcons.strokeRoundedDownload04,
            style: MushafTasmeeActionStyle.filled,
            onTap: notifier.downloadModel,
          ),
        ],
      );
    }

    return Container(
      padding: EdgeInsets.all(context.insets.md),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.lg),
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: body,
        ),
      ),
    );
  }
}
