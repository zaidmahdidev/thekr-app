import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_khatma_planner.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_khatma.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_khatma_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/khatma/mushaf_khatma_format.dart';

/// An active khatma at a glance: its name and progress ring, today's
/// portion with how much of it is read, and the two things one does with
/// it: start reading, or mark «قرأت حتى هنا» up to the page on screen.
class MushafKhatmaCard extends ConsumerWidget {
  const MushafKhatmaCard({
    super.key,
    required this.khatma,
    required this.palette,
    required this.onRead,
    required this.onOpen,
  });

  final MushafKhatma khatma;
  final MushafPalette palette;

  /// Opens the reader on [page].
  final ValueChanged<int> onRead;

  /// Opens the khatma's details.
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = khatma;
    final page = ref.watch(mushafReaderProvider.select((s) => s.page));
    final today = k.today;
    final done = MushafKhatmaPlanner.todayDone(k);
    final todayRead = MushafKhatmaPlanner.todayRead(k);
    final radius = BorderRadius.circular(context.corners.lg);
    final canMark =
        today != null && page >= today.fromPage && page <= k.toPage && !done;
    // Where reading resumes: the first unread page of today's portion.
    var resume = today?.fromPage ?? k.fromPage;
    if (today != null) {
      for (var p = today.fromPage; p <= today.toPage; p++) {
        if (!k.read.contains(p)) {
          resume = p;
          break;
        }
      }
    }

    return Material(
      color: palette.card,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onOpen,
        child: Padding(
          padding: EdgeInsets.all(context.insets.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _Ring(palette: palette, value: k.progress),
                  SizedBox(width: context.insets.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          k.round > 1
                              ? '${k.name} · الختمة ${AppDigits.of(k.round)}'
                              : k.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textStyles.titleSmall?.copyWith(
                            color: palette.ink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${MushafKhatmaFormat.pages(k.readCount)} من ${AppDigits.of(k.totalPages)}'
                          ' · الختم ${MushafKhatmaFormat.date(MushafKhatmaPlanner.expectedEnd(k, DateTime.now()))}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textStyles.labelSmall?.copyWith(
                            color: palette.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppIcon(
                    HugeIcons.strokeRoundedArrowRight01,
                    size: 18.sp,
                    color: palette.inkMuted,
                  ),
                ],
              ),
              if (today != null) ...[
                SizedBox(height: context.insets.md),
                Row(
                  children: [
                    Text(
                      done ? 'أتممت ورد اليوم' : 'ورد اليوم',
                      style: context.textStyles.labelLarge?.copyWith(
                        color: done ? palette.brand : palette.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (done) ...[
                      SizedBox(width: 4.w),
                      AppIcon(
                        HugeIcons.strokeRoundedCheckmarkCircle02,
                        size: 16.sp,
                        color: palette.brand,
                      ),
                    ],
                    const Spacer(),
                    Text(
                      '${AppDigits.of(todayRead)}/${AppDigits.of(today.pageCount)} ص',
                      style: context.textStyles.labelSmall?.copyWith(
                        color: palette.inkMuted,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  MushafKhatmaFormat.portion(today),
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: palette.ink,
                  ),
                ),
                SizedBox(height: 6.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(context.corners.sm),
                  child: LinearProgressIndicator(
                    value: today.pageCount == 0
                        ? 0
                        : todayRead / today.pageCount,
                    minHeight: 5.h,
                    color: palette.brand,
                    backgroundColor: palette.brand.withValues(alpha: 0.15),
                  ),
                ),
                SizedBox(height: context.insets.sm),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.brand,
                          foregroundColor: palette.onBrand,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              context.corners.md,
                            ),
                          ),
                        ),
                        onPressed: () => onRead(resume),
                        icon: AppIcon(
                          HugeIcons.strokeRoundedBookOpen01,
                          size: 18.sp,
                          color: palette.onBrand,
                        ),
                        label: Text(done ? 'تابع القراءة' : 'ابدأ القراءة'),
                      ),
                    ),
                    if (canMark) ...[
                      SizedBox(width: context.insets.sm),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.brand,
                            side: BorderSide(
                              color: palette.brand.withValues(alpha: 0.5),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                context.corners.md,
                              ),
                            ),
                          ),
                          onPressed: () => ref
                              .read(mushafKhatmaProvider.notifier)
                              .markUpTo(k.id, page),
                          child: Text(
                            'قرأت حتى ص ${AppDigits.of(page)}',
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The khatma's progress, as a ring with its percentage.
class _Ring extends StatelessWidget {
  const _Ring({required this.palette, required this.value});

  final MushafPalette palette;
  final double value;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 44.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: 4,
              color: palette.brand,
              backgroundColor: palette.brand.withValues(alpha: 0.15),
            ),
          ),
          Text(
            '${AppDigits.of((value * 100).floor())}%',
            style: context.textStyles.labelSmall?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
