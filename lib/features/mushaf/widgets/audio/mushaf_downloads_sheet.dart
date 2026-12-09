import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_reciter.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_audio_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_downloads_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_reciter_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_surah_picker.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';

/// Recitations for offline listening: download a range of surahs for a
/// reciter, and manage what is saved.
Future<void> showMushafDownloads(BuildContext context) {
  return showMushafModal<void>(
    context,
    builder: (_) => const _DownloadsSheet(),
  );
}

class _DownloadsSheet extends ConsumerStatefulWidget {
  const _DownloadsSheet();

  @override
  ConsumerState<_DownloadsSheet> createState() => _DownloadsSheetState();
}

class _DownloadsSheetState extends ConsumerState<_DownloadsSheet> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final saved = ref.watch(mushafSavedSurahsProvider);
    final count = saved.values.fold<int>(0, (n, l) => n + l.length);

    return MushafSheet(
      fill: true,
      padded: false,
      title: 'تحميل التلاوات',
      subtitle: 'للاستماع دون إنترنت',
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.insets.md),
            child: _Tabs(
              palette: palette,
              saved: _saved,
              savedCount: count,
              onChanged: (v) => setState(() => _saved = v),
            ),
          ),
          SizedBox(height: context.insets.sm),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _saved
                  ? _SavedTab(key: const ValueKey('saved'), palette: palette)
                  : _DownloadTab(key: const ValueKey('new'), palette: palette),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.palette,
    required this.saved,
    required this.savedCount,
    required this.onChanged,
  });

  final MushafPalette palette;
  final bool saved;
  final int savedCount;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tab(String title, bool value) {
      final on = saved == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(vertical: 10.h),
            decoration: BoxDecoration(
              color: on ? palette.brand : Colors.transparent,
              borderRadius: BorderRadius.circular(context.corners.md),
            ),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: context.textStyles.labelLarge?.copyWith(
                color: on ? palette.onBrand : palette.ink,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.lg),
      ),
      child: Row(
        children: [
          tab('تحميل', false),
          tab('المحمّلة (${AppDigits.of(savedCount)})', true),
        ],
      ),
    );
  }
}

/// Choose a range of surahs and a reciter, then download.
class _DownloadTab extends ConsumerStatefulWidget {
  const _DownloadTab({super.key, required this.palette});

  final MushafPalette palette;

  @override
  ConsumerState<_DownloadTab> createState() => _DownloadTabState();
}

class _DownloadTabState extends ConsumerState<_DownloadTab> {
  int _from = 1;
  int _to = 1;
  late MushafReciter _reciter = ref.read(mushafAudioProvider).reciter;

  int get _verses {
    var n = 0;
    final a = _from <= _to ? _from : _to;
    final b = _from <= _to ? _to : _from;
    for (var s = a; s <= b; s++) {
      n += MushafEngine.surah(s)?.ayahCount ?? 0;
    }
    return n;
  }

  String _surahName(int n) =>
      '${AppDigits.of(n)}. ${MushafEngine.surah(n)?.plainName ?? ''}';

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final downloads = ref.watch(mushafDownloadsProvider);
    final job = downloads.job;

    return ListView(
      padding: EdgeInsets.all(context.insets.md),
      children: [
        Row(
          children: [
            Expanded(
              child: _Field(
                palette: palette,
                title: 'من سورة',
                value: _surahName(_from),
                onTap: () async {
                  final v = await showMushafSurahPicker(
                    context,
                    title: 'من سورة',
                    initial: _from,
                  );
                  if (v != null) {
                    setState(() {
                      _from = v;
                      if (_to < v) _to = v;
                    });
                  }
                },
              ),
            ),
            SizedBox(width: context.insets.sm),
            Expanded(
              child: _Field(
                palette: palette,
                title: 'إلى سورة',
                value: _surahName(_to),
                onTap: () async {
                  final v = await showMushafSurahPicker(
                    context,
                    title: 'إلى سورة',
                    initial: _to,
                  );
                  if (v != null) {
                    setState(() {
                      _to = v;
                      if (_from > v) _from = v;
                    });
                  }
                },
              ),
            ),
          ],
        ),
        SizedBox(height: context.insets.sm),
        _Field(
          palette: palette,
          title: 'القارئ',
          value: '${_reciter.name} · ${_reciter.style}',
          onTap: () async {
            final r = await showMushafReciters(context);
            if (r != null) setState(() => _reciter = r);
          },
        ),
        SizedBox(height: context.insets.sm),
        Text(
          '${AppDigits.of(_verses)} آية · تُحفظ على جهازك وتعمل دون إنترنت',
          textAlign: TextAlign.center,
          style: context.textStyles.labelMedium?.copyWith(
            color: palette.inkMuted,
          ),
        ),
        SizedBox(height: context.insets.md),
        if (job != null)
          _Progress(palette: palette, job: job)
        else ...[
          if (downloads.failed)
            Padding(
              padding: EdgeInsets.only(bottom: context.insets.sm),
              child: Text(
                'توقف التحميل، تحقّق من الاتصال ثم أعد المحاولة. ما حُمّل محفوظ.',
                textAlign: TextAlign.center,
                style: context.textStyles.labelMedium?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: palette.brand,
              foregroundColor: palette.onBrand,
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.corners.lg),
              ),
            ),
            onPressed: () => ref
                .read(mushafDownloadsProvider.notifier)
                .start(_reciter, _from, _to),
            icon: AppIcon(
              HugeIcons.strokeRoundedDownload04,
              color: palette.onBrand,
            ),
            label: const Text('تحميل'),
          ),
        ],
      ],
    );
  }
}

class _Progress extends ConsumerWidget {
  const _Progress({required this.palette, required this.job});

  final MushafPalette palette;
  final MushafDownloadJob job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.all(context.insets.md),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'جارٍ تحميل سورة ${MushafEngine.surah(job.surah)?.plainName ?? ''}',
                  style: context.textStyles.titleSmall?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${AppDigits.of((job.progress * 100).round())}%',
                style: context.textStyles.labelLarge?.copyWith(
                  color: palette.brand,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: context.insets.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(context.corners.sm),
            child: LinearProgressIndicator(
              value: job.progress == 0 ? null : job.progress,
              minHeight: 6.h,
              color: palette.brand,
              backgroundColor: palette.brand.withValues(alpha: 0.15),
            ),
          ),
          SizedBox(height: context.insets.sm),
          Text(
            '${job.reciter.name} · يستمر التحميل وأنت تقرأ',
            style: context.textStyles.labelSmall?.copyWith(
              color: palette.inkMuted,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () =>
                  ref.read(mushafDownloadsProvider.notifier).cancel(),
              child: Text(
                'إيقاف',
                style: TextStyle(color: context.colors.error),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What is saved, filtered by reciter: play or delete each surah.
class _SavedTab extends ConsumerStatefulWidget {
  const _SavedTab({super.key, required this.palette});

  final MushafPalette palette;

  @override
  ConsumerState<_SavedTab> createState() => _SavedTabState();
}

class _SavedTabState extends ConsumerState<_SavedTab> {
  /// Reciter id shown, or null for all.
  String? _filter;

  Future<bool> _confirm(String message) async {
    final palette = widget.palette;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: palette.surface,
        content: Text(message, style: TextStyle(color: palette.ink)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: Text('إلغاء', style: TextStyle(color: palette.inkMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: Text('حذف', style: TextStyle(color: context.colors.error)),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final saved = ref.watch(mushafSavedSurahsProvider);
    final notifier = ref.read(mushafDownloadsProvider.notifier);

    if (saved.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(context.insets.lg),
          child: Text(
            'لا توجد تلاوات محمّلة بعد',
            style: context.textStyles.bodyMedium?.copyWith(
              color: palette.inkMuted,
            ),
          ),
        ),
      );
    }

    final rows = <(MushafReciter, int)>[
      for (final e in saved.entries)
        if (_filter == null || e.key.id == _filter)
          for (final s in e.value) (e.key, s),
    ];
    final total = saved.values.fold<int>(0, (n, l) => n + l.length);

    return Column(
      children: [
        SizedBox(
          height: 44.h,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: context.insets.md),
            children: [
              _Chip(
                palette: palette,
                title: 'الكل (${AppDigits.of(total)})',
                on: _filter == null,
                onTap: () => setState(() => _filter = null),
              ),
              for (final e in saved.entries)
                _Chip(
                  palette: palette,
                  title:
                      '${e.key.name}${e.key.style == 'مرتل' ? '' : ' (${e.key.style})'} '
                      '(${AppDigits.of(e.value.length)})',
                  on: _filter == e.key.id,
                  onTap: () => setState(() => _filter = e.key.id),
                ),
            ],
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: () async {
              final reciter = _filter == null
                  ? null
                  : MushafReciter.byId(_filter);
              final ok = await _confirm(
                reciter == null
                    ? 'حذف كل التلاوات المحمّلة؟'
                    : 'حذف كل تلاوات ${reciter.name} المحمّلة؟',
              );
              if (ok) {
                notifier.deleteAll(reciter);
                setState(() => _filter = null);
              }
            },
            icon: AppIcon(
              HugeIcons.strokeRoundedDelete02,
              size: 18.sp,
              color: context.colors.error,
            ),
            label: Text(
              _filter == null ? 'حذف الكل' : 'حذف تلاوات هذا القارئ',
              style: TextStyle(color: context.colors.error),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(
              context.insets.md,
              0,
              context.insets.md,
              context.insets.md,
            ),
            itemCount: rows.length,
            separatorBuilder: (_, _) => SizedBox(height: context.insets.sm),
            itemBuilder: (context, i) {
              final (reciter, surah) = rows[i];
              final s = MushafEngine.surah(surah);
              return Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.insets.md,
                  vertical: 8.h,
                ),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(context.corners.lg),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${AppDigits.of(surah)}. سورة ${s?.plainName ?? ''}',
                            style: context.textStyles.titleSmall?.copyWith(
                              color: palette.ink,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${reciter.name} · ${reciter.style}',
                            style: context.textStyles.labelSmall?.copyWith(
                              color: palette.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'تشغيل',
                      onPressed: () async {
                        final audio = ref.read(mushafAudioProvider.notifier);
                        await audio.setReciter(reciter);
                        final first = MushafEngine.ayahOf(surah, 1)?.uq;
                        if (first != null) await audio.playFrom(first);
                        if (context.mounted) Navigator.of(context).maybePop();
                      },
                      icon: AppIcon(
                        HugeIcons.strokeRoundedPlay,
                        color: palette.brand,
                      ),
                    ),
                    IconButton(
                      tooltip: 'حذف',
                      onPressed: () async {
                        final ok = await _confirm(
                          'حذف سورة ${s?.plainName ?? ''} (${reciter.name})؟',
                        );
                        if (ok) notifier.deleteSurah(reciter, surah);
                      },
                      icon: AppIcon(
                        HugeIcons.strokeRoundedDelete02,
                        color: context.colors.error,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.palette,
    required this.title,
    required this.on,
    required this.onTap,
  });

  final MushafPalette palette;
  final String title;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(end: context.insets.sm, top: 4.h),
      child: Material(
        color: on ? palette.brand : palette.card,
        borderRadius: BorderRadius.circular(context.corners.xl),
        child: InkWell(
          borderRadius: BorderRadius.circular(context.corners.xl),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            child: Text(
              title,
              style: context.textStyles.labelLarge?.copyWith(
                color: on ? palette.onBrand : palette.ink,
                fontWeight: on ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.palette,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final MushafPalette palette;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(context.corners.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(context.corners.lg),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.insets.md,
            vertical: 10.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.textStyles.labelSmall?.copyWith(
                  color: palette.inkMuted,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleSmall?.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  AppIcon(
                    HugeIcons.strokeRoundedArrowDown01,
                    size: 16.sp,
                    color: palette.inkMuted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
