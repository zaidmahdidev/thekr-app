import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_khatma.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_khatma_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_stepper.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_switch.dart';
import 'package:thekr_app/features/mushaf/widgets/khatma/mushaf_khatma_format.dart';

/// Starts a khatma: how many days, from where, how the days are cut, what
/// to do after a missed day, and a daily reminder. The daily share and the
/// end date are shown as the choices change. Returns the new khatma.
Future<MushafKhatma?> showNewKhatmaSheet(BuildContext context) {
  return showMushafModal<MushafKhatma>(
    context,
    builder: (_) => const _NewKhatma(),
  );
}

class _NewKhatma extends ConsumerStatefulWidget {
  const _NewKhatma();

  @override
  ConsumerState<_NewKhatma> createState() => _NewKhatmaState();
}

class _NewKhatmaState extends ConsumerState<_NewKhatma> {
  static const _presets = [7, 10, 15, 20, 30, 60];

  final _name = TextEditingController();
  int _days = 30;
  bool _custom = false;
  bool _fromHere = false;
  MushafKhatmaSplit _split = MushafKhatmaSplit.pages;
  MushafKhatmaCatchUp _catchUp = MushafKhatmaCatchUp.redistribute;
  bool _remind = true;
  bool _continuous = false;
  TimeOfDay _time = const TimeOfDay(hour: 5, minute: 30);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  void _create(int fromPage) {
    final k = ref
        .read(mushafKhatmaProvider.notifier)
        .create(
          name: _name.text.trim().isEmpty ? 'ختمة' : _name.text,
          fromPage: fromPage,
          toPage: MushafEngine.pageCount,
          days: _days,
          split: _split,
          catchUp: _catchUp,
          reminderMinutes: _remind ? _time.hour * 60 + _time.minute : null,
          continuous: _continuous,
        );
    Navigator.of(context).pop(k);
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final page = ref.watch(mushafReaderProvider.select((s) => s.page));
    final from = _fromHere ? page : 1;
    final pages = MushafEngine.pageCount - from + 1;
    final perDay = math.max(1, (pages / _days).ceil());
    final end = DateTime.now().add(Duration(days: _days - 1));

    Widget section(String title) => Padding(
      padding: EdgeInsets.only(top: context.insets.md, bottom: 6.h),
      child: Text(
        title,
        style: context.textStyles.labelLarge?.copyWith(
          color: palette.inkMuted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return MushafSheet(
      title: 'ختمة جديدة',
      footer: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: palette.brand,
          foregroundColor: palette.onBrand,
          padding: EdgeInsets.symmetric(vertical: 12.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.corners.lg),
          ),
        ),
        onPressed: () => _create(from),
        child: const Text('ابدأ الختمة'),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _name,
            textInputAction: TextInputAction.done,
            style: context.textStyles.bodyLarge?.copyWith(color: palette.ink),
            decoration: InputDecoration(
              hintText: 'اسم الختمة (مثل: ختمة رمضان)',
              hintStyle: context.textStyles.bodyMedium?.copyWith(
                color: palette.inkMuted,
              ),
              filled: true,
              fillColor: palette.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(context.corners.lg),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          section('المدة'),
          Wrap(
            spacing: context.insets.sm,
            runSpacing: context.insets.sm,
            children: [
              for (final d in _presets)
                _Choice(
                  palette: palette,
                  label: MushafKhatmaFormat.days(d),
                  selected: !_custom && _days == d,
                  onTap: () => setState(() {
                    _custom = false;
                    _days = d;
                  }),
                ),
              _Choice(
                palette: palette,
                label: 'مدة أخرى',
                selected: _custom,
                onTap: () => setState(() => _custom = true),
              ),
            ],
          ),
          if (_custom) ...[
            SizedBox(height: context.insets.sm),
            MushafStepper(
              palette: palette,
              title: 'عدد الأيام',
              value: _days,
              min: 1,
              max: 365,
              format: MushafKhatmaFormat.days,
              onChanged: (v) => setState(() => _days = v),
            ),
          ],
          SizedBox(height: context.insets.sm),
          // What the choice means, in plain words.
          Container(
            padding: EdgeInsets.all(context.insets.md),
            decoration: BoxDecoration(
              color: palette.brand.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(context.corners.lg),
            ),
            child: Text(
              '${MushafKhatmaFormat.pages(perDay)} يوميًا '
              '(${MushafKhatmaFormat.dailyJuz(perDay)})، '
              'وتختم بإذن الله يوم ${MushafKhatmaFormat.date(end)}',
              style: context.textStyles.bodyMedium?.copyWith(
                color: palette.ink,
                height: 1.6,
              ),
            ),
          ),
          section('البداية'),
          Row(
            children: [
              Expanded(
                child: _Choice(
                  palette: palette,
                  label: 'من الفاتحة',
                  selected: !_fromHere,
                  onTap: () => setState(() => _fromHere = false),
                ),
              ),
              SizedBox(width: context.insets.sm),
              Expanded(
                child: _Choice(
                  palette: palette,
                  label: 'من الصفحة ${AppDigits.of(page)}',
                  selected: _fromHere,
                  onTap: () => setState(() => _fromHere = true),
                ),
              ),
            ],
          ),
          section('تقسيم الورد'),
          _Options<MushafKhatmaSplit>(
            palette: palette,
            values: MushafKhatmaSplit.values,
            selected: _split,
            title: (s) => s.title,
            description: (s) => s.description,
            onChanged: (s) => setState(() => _split = s),
          ),
          section('إذا فاتك يوم'),
          _Options<MushafKhatmaCatchUp>(
            palette: palette,
            values: MushafKhatmaCatchUp.values,
            selected: _catchUp,
            title: (c) => c.title,
            description: (c) => c.description,
            onChanged: (c) => setState(() => _catchUp = c),
          ),
          SizedBox(height: context.insets.md),
          _SwitchRow(
            palette: palette,
            title: 'ختمة مستمرة',
            subtitle: 'عند إتمامها تبدأ ختمة جديدة بنفس الإعدادات تلقائيًا',
            value: _continuous,
            onChanged: (v) => setState(() => _continuous = v),
          ),
          SizedBox(height: context.insets.sm),
          Material(
            color: palette.card,
            borderRadius: BorderRadius.circular(context.corners.lg),
            child: InkWell(
              borderRadius: BorderRadius.circular(context.corners.lg),
              onTap: _remind ? _pickTime : () => setState(() => _remind = true),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.insets.md,
                  vertical: 8.h,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'تذكير يومي',
                            style: context.textStyles.titleSmall?.copyWith(
                              color: palette.ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _remind
                                ? 'الساعة ${_time.format(context)} · اضغط للتغيير'
                                : 'بدون تذكير',
                            style: context.textStyles.labelSmall?.copyWith(
                              color: palette.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    MushafSwitch(
                      value: _remind,
                      onChanged: (v) => setState(() => _remind = v),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A rounded choice chip of the sheet.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final MushafPalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.lg);
    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: selected ? palette.brand : palette.card,
          borderRadius: radius,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: context.textStyles.labelLarge?.copyWith(
            color: selected ? palette.onBrand : palette.ink,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// Two or three options side by side, the chosen one's description below.
class _Options<T> extends StatelessWidget {
  const _Options({
    required this.palette,
    required this.values,
    required this.selected,
    required this.title,
    required this.description,
    required this.onChanged,
  });

  final MushafPalette palette;
  final List<T> values;
  final T selected;
  final String Function(T) title;
  final String Function(T) description;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var i = 0; i < values.length; i++) ...[
              if (i > 0) SizedBox(width: context.insets.sm),
              Expanded(
                child: _Choice(
                  palette: palette,
                  label: title(values[i]),
                  selected: values[i] == selected,
                  onTap: () => onChanged(values[i]),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          description(selected),
          style: context.textStyles.labelSmall?.copyWith(
            color: palette.inkMuted,
          ),
        ),
      ],
    );
  }
}

/// A setting with a switch, in the sheet's card style.
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.palette,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final MushafPalette palette;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.lg);
    return Material(
      color: palette.card,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: () => onChanged(!value),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.insets.md,
            vertical: 8.h,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.textStyles.titleSmall?.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.w600,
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
              MushafSwitch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}
