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
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_confirm_dialog.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_switch.dart';
import 'package:thekr_app/features/mushaf/widgets/khatma/mushaf_khatma_format.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// A khatma in full: its numbers, a calendar of its days, and its
/// settings (name, reminder, what a missed day does), with delete.
Future<void> showKhatmaDetails(BuildContext context, String id) {
  return showMushafModal<void>(context, builder: (_) => _Details(id: id));
}

class _Details extends ConsumerWidget {
  const _Details({required this.id});

  final String id;

  Future<void> _rename(BuildContext context, WidgetRef ref, String name) async {
    final controller = TextEditingController(text: name);
    final next = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.l10n.qKhatmaName),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(),
            child: Text(context.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(controller.text),
            child: Text(context.l10n.qSave),
          ),
        ],
      ),
    );
    if (next != null) ref.read(mushafKhatmaProvider.notifier).rename(id, next);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final k = ref
        .watch(mushafKhatmaProvider)
        .where((x) => x.id == id)
        .firstOrNull;
    if (k == null) return const SizedBox.shrink();
    final notifier = ref.read(mushafKhatmaProvider.notifier);
    final now = DateTime.now();
    final days = MushafKhatmaPlanner.calendar(k, now);
    final minutes = k.reminderMinutes;

    return MushafSheet(
      title: k.name,
      subtitle: k.finished
          ? context.l10n.khatmaFinishedOn(MushafKhatmaFormat.date(k.finishedAt!))
          : context.l10n.khatmaStartedEnds(MushafKhatmaFormat.date(k.startDate), MushafKhatmaFormat.date(MushafKhatmaPlanner.expectedEnd(k, now))),
      actions: [
        IconButton(
          tooltip: context.l10n.qRename,
          onPressed: () => _rename(context, ref, k.name),
          icon: AppIcon(
            HugeIcons.strokeRoundedPencilEdit01,
            size: 20.sp,
            color: palette.inkMuted,
          ),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _Stat(
                palette: palette,
                value: '${AppDigits.of((k.progress * 100).floor())}%',
                label: context.l10n.qProgress,
              ),
              _Stat(
                palette: palette,
                value: AppDigits.of(k.readCount),
                label: context.l10n.ofPages(AppDigits.of(k.totalPages)),
              ),
              _Stat(
                palette: palette,
                value: AppDigits.of(MushafKhatmaPlanner.streak(k, now)),
                label: context.l10n.qDaysInARow,
              ),
            ],
          ),
          SizedBox(height: context.insets.md),
          Text(
            context.l10n.qDays,
            style: context.textStyles.labelLarge?.copyWith(
              color: palette.inkMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 6.h),
          Wrap(
            spacing: 5.w,
            runSpacing: 5.w,
            children: [
              for (final (date, state) in days)
                _Day(palette: palette, date: date, state: state),
            ],
          ),
          SizedBox(height: 6.h),
          _Legend(palette: palette),
          if (!k.finished) ...[
            SizedBox(height: context.insets.md),
            Text(
              context.l10n.qIfYouMissADay,
              style: context.textStyles.labelLarge?.copyWith(
                color: palette.inkMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 6.h),
            SegmentedButton<MushafKhatmaCatchUp>(
              segments: [
                for (final c in MushafKhatmaCatchUp.values)
                  ButtonSegment(value: c, label: Text(c.title)),
              ],
              selected: {k.catchUp},
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                foregroundColor: palette.ink,
                selectedForegroundColor: palette.onBrand,
                selectedBackgroundColor: palette.brand,
                side: BorderSide(color: palette.brand.withValues(alpha: 0.4)),
              ),
              onSelectionChanged: (s) => notifier.setCatchUp(id, s.first),
            ),
            SizedBox(height: 4.h),
            Text(
              k.catchUp.description,
              style: context.textStyles.labelSmall?.copyWith(
                color: palette.inkMuted,
              ),
            ),
            SizedBox(height: context.insets.md),
            Material(
              color: palette.card,
              borderRadius: BorderRadius.circular(context.corners.lg),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.corners.lg),
                ),
                onTap: () => notifier.setContinuous(id, !k.continuous),
                title: Text(
                  context.l10n.qContinuousKhatma,
                  style: context.textStyles.titleSmall?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  context.l10n.qWhenItIsDoneA,
                  style: context.textStyles.labelSmall?.copyWith(
                    color: palette.inkMuted,
                  ),
                ),
                trailing: MushafSwitch(
                  value: k.continuous,
                  onChanged: (v) => notifier.setContinuous(id, v),
                ),
              ),
            ),
            SizedBox(height: context.insets.sm),
            Material(
              color: palette.card,
              borderRadius: BorderRadius.circular(context.corners.lg),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.corners.lg),
                ),
                onTap: minutes == null
                    ? null
                    : () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                            hour: minutes ~/ 60,
                            minute: minutes % 60,
                          ),
                        );
                        if (picked != null) {
                          notifier.setReminder(
                            id,
                            picked.hour * 60 + picked.minute,
                          );
                        }
                      },
                title: Text(
                  context.l10n.reminderDaily,
                  style: context.textStyles.titleSmall?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  minutes == null
                      ? context.l10n.qNoReminder
                      : context.l10n.reminderAt(TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context)),
                  style: context.textStyles.labelSmall?.copyWith(
                    color: palette.inkMuted,
                  ),
                ),
                trailing: MushafSwitch(
                  value: minutes != null,
                  onChanged: (v) =>
                      notifier.setReminder(id, v ? 5 * 60 + 30 : null),
                ),
              ),
            ),
          ],
          SizedBox(height: context.insets.md),
          TextButton.icon(
            onPressed: () async {
              final ok = await showMushafConfirm(
                context,
                title: context.l10n.deleteNamedQ(k.name),
                message: context.l10n.qYourProgressInThisKhatma,
              );
              if (!ok || !context.mounted) return;
              notifier.delete(id);
              Navigator.of(context).pop();
            },
            icon: AppIcon(
              HugeIcons.strokeRoundedDelete02,
              size: 18.sp,
              color: context.colors.error,
            ),
            label: Text(
              context.l10n.qDeleteKhatma,
              style: context.textStyles.labelLarge?.copyWith(
                color: context.colors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.palette,
    required this.value,
    required this.label,
  });

  final MushafPalette palette;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 3.w),
        padding: EdgeInsets.symmetric(vertical: context.insets.sm),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(context.corners.lg),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: context.textStyles.titleMedium?.copyWith(
                color: palette.brand,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.labelSmall?.copyWith(
                color: palette.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One day of the calendar: its date number, coloured by how it went.
class _Day extends StatelessWidget {
  const _Day({required this.palette, required this.date, required this.state});

  final MushafPalette palette;
  final DateTime date;
  final MushafKhatmaDayState state;

  @override
  Widget build(BuildContext context) {
    final (fill, ink) = switch (state) {
      MushafKhatmaDayState.done => (palette.brand, palette.onBrand),
      MushafKhatmaDayState.partial => (
        palette.brand.withValues(alpha: 0.35),
        palette.ink,
      ),
      MushafKhatmaDayState.missed => (
        context.colors.error.withValues(alpha: 0.15),
        context.colors.error,
      ),
      MushafKhatmaDayState.today => (palette.accent, palette.ink),
      MushafKhatmaDayState.upcoming => (palette.card, palette.inkMuted),
    };
    return Container(
      width: 30.w,
      height: 30.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(context.corners.md),
      ),
      child: Text(
        AppDigits.of(date.day),
        style: context.textStyles.labelSmall?.copyWith(
          color: ink,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.palette});

  final MushafPalette palette;

  @override
  Widget build(BuildContext context) {
    Widget item(Color color, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10.w,
          height: 10.w,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(context.corners.sm),
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          text,
          style: context.textStyles.labelSmall?.copyWith(
            color: palette.inkMuted,
          ),
        ),
      ],
    );
    return Wrap(
      spacing: context.insets.md,
      runSpacing: 4.h,
      children: [
        item(palette.brand, context.l10n.qComplete),
        item(palette.brand.withValues(alpha: 0.35), context.l10n.qPartial),
        item(context.colors.error.withValues(alpha: 0.4), context.l10n.qMissed),
        item(palette.accent, context.l10n.khatmaDayToday),
      ],
    );
  }
}
