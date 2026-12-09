import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:just_audio/just_audio.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_reciter.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_audio_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';

/// Picks the reciter. Returns the chosen one, or null.
Future<MushafReciter?> showMushafReciters(BuildContext context) {
  return showMushafModal<MushafReciter>(
    context,
    builder: (_) => const _ReciterSheet(),
  );
}

/// Every reciter as a card: initial, name and style, a sample to hear the
/// voice before choosing (al-Fatiha's first verse), the current one marked
/// and listed first.
class _ReciterSheet extends ConsumerStatefulWidget {
  const _ReciterSheet();

  @override
  ConsumerState<_ReciterSheet> createState() => _ReciterSheetState();
}

class _ReciterSheetState extends ConsumerState<_ReciterSheet> {
  final AudioPlayer _sample = AudioPlayer();

  /// Reciter whose sample is loading or playing.
  String? _sampling;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _sample.playerStateStream.listen((s) {
      if (!mounted) return;
      if (s.processingState == ProcessingState.completed) {
        setState(() => _sampling = null);
      } else {
        setState(
          () => _loading =
              s.processingState == ProcessingState.loading ||
              s.processingState == ProcessingState.buffering,
        );
      }
    });
  }

  @override
  void dispose() {
    _sample.dispose();
    super.dispose();
  }

  Future<void> _toggleSample(MushafReciter r) async {
    if (_sampling == r.id) {
      await _sample.stop();
      setState(() => _sampling = null);
      return;
    }
    // The sample would talk over a recitation that is playing.
    final audio = ref.read(mushafAudioProvider);
    if (audio.playing) {
      await ref.read(mushafAudioProvider.notifier).togglePause();
    }
    setState(() => _sampling = r.id);
    try {
      await _sample.setUrl(r.urlOf(1, 1));
      await _sample.play();
    } catch (_) {
      if (mounted) setState(() => _sampling = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final current = ref.watch(mushafAudioProvider.select((s) => s.reciter));
    final reciters = [
      current,
      for (final r in MushafReciter.all)
        if (r.id != current.id) r,
    ];

    return MushafSheet(
      fill: true,
      padded: false,
      title: 'القارئ',
      subtitle:
          '${AppDigits.of(reciters.length)} قارئاً · استمع لعينة قبل الاختيار',
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          context.insets.md,
          0,
          context.insets.md,
          context.insets.md,
        ),
        itemCount: reciters.length,
        separatorBuilder: (_, _) => SizedBox(height: context.insets.sm),
        itemBuilder: (context, i) {
          final r = reciters[i];
          return _ReciterCard(
            palette: palette,
            reciter: r,
            selected: r.id == current.id,
            sampling: _sampling == r.id,
            loading: _sampling == r.id && _loading,
            onSample: () => _toggleSample(r),
            onTap: () => Navigator.of(context).pop(r),
          );
        },
      ),
    );
  }
}

/// First letter of the family name ("الحصري" -> "ح"): first names repeat
/// (محمد، محمود...), family names tell reciters apart.
String _initial(String name) {
  final last = name.trim().split(' ').last;
  final bare = last.startsWith('ال') && last.length > 2
      ? last.substring(2)
      : last;
  return bare.characters.first;
}

class _ReciterCard extends StatelessWidget {
  const _ReciterCard({
    required this.palette,
    required this.reciter,
    required this.selected,
    required this.sampling,
    required this.loading,
    required this.onSample,
    required this.onTap,
  });

  final MushafPalette palette;
  final MushafReciter reciter;
  final bool selected;
  final bool sampling;
  final bool loading;
  final VoidCallback onSample;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.lg);

    return Material(
      color: selected ? palette.brand.withValues(alpha: 0.1) : palette.card,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(context.insets.sm),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? palette.brand : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? palette.brand
                      : palette.brand.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _initial(reciter.name),
                  style: context.textStyles.titleMedium?.copyWith(
                    color: selected ? palette.onBrand : palette.brand,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(width: context.insets.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reciter.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleSmall?.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 1.h,
                          ),
                          decoration: BoxDecoration(
                            color: palette.accent.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(
                              context.corners.xl,
                            ),
                          ),
                          child: Text(
                            reciter.style,
                            style: context.textStyles.labelSmall?.copyWith(
                              color: palette.ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (selected) ...[
                          SizedBox(width: 6.w),
                          AppIcon(
                            HugeIcons.strokeRoundedTick02,
                            size: 14.sp,
                            color: palette.brand,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'المختار',
                            style: context.textStyles.labelSmall?.copyWith(
                              color: palette.brand,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Tooltip(
                message: sampling ? 'إيقاف العينة' : 'استمع لعينة',
                child: InkResponse(
                  onTap: onSample,
                  radius: 24.r,
                  child: Container(
                    width: 40.w,
                    height: 40.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: palette.brand.withValues(alpha: 0.4),
                      ),
                      color: sampling
                          ? palette.brand.withValues(alpha: 0.12)
                          : Colors.transparent,
                    ),
                    child: loading
                        ? SizedBox.square(
                            dimension: 18.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: palette.brand,
                            ),
                          )
                        : AppIcon(
                            sampling
                                ? HugeIcons.strokeRoundedStop
                                : HugeIcons.strokeRoundedPlay,
                            size: 18.sp,
                            color: palette.brand,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
