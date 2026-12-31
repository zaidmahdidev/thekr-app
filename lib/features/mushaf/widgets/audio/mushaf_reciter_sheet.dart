import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:just_audio/just_audio.dart';
import 'package:thekr_app/core/services/app_audio.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_reciter.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_audio_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reciter_favorites_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Picks the reciter. Returns the chosen one, or null.
Future<MushafReciter?> showMushafReciters(BuildContext context) {
  return showMushafModal<MushafReciter>(
    context,
    builder: (_) => const _ReciterSheet(),
  );
}

/// Every reciter on one line: initial, name and style, a sample to hear the
/// voice before choosing (al-Fatiha's first verse), the current one ticked.
/// Starred reciters come first, under «المفضّلون».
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

  /// Brings back what the samples paused (the recitation, the radio).
  void Function()? _resume;

  void _endSample() {
    _resume?.call();
    _resume = null;
  }

  @override
  void initState() {
    super.initState();
    _sample.playerStateStream.listen((s) {
      if (!mounted) return;
      if (s.processingState == ProcessingState.completed) {
        _endSample();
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
    _endSample();
    _sample.dispose();
    super.dispose();
  }

  Future<void> _toggleSample(MushafReciter r) async {
    if (_sampling == r.id) {
      await _sample.stop();
      _endSample();
      setState(() => _sampling = null);
      return;
    }
    // The sample must not talk over what plays: it pauses until the
    // samples end (one sample after another keeps it paused).
    _resume ??= await AppAudio.interject();
    if (!mounted) return;
    setState(() => _sampling = r.id);
    try {
      await _sample.setUrl(r.urlOf(1, 1));
      await _sample.play();
    } catch (_) {
      _endSample();
      if (mounted) setState(() => _sampling = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final current = ref.watch(mushafAudioProvider.select((s) => s.reciter));
    final favoriteIds = ref.watch(mushafReciterFavoritesProvider);
    final favorites = [
      for (final id in favoriteIds)
        if (MushafReciter.all.any((r) => r.id == id)) MushafReciter.byId(id),
    ];
    final others = [
      for (final r in MushafReciter.all)
        if (!favoriteIds.contains(r.id)) r,
    ];

    Widget row(MushafReciter r) => _ReciterRow(
      palette: palette,
      reciter: r,
      selected: r.id == current.id,
      favorite: favoriteIds.contains(r.id),
      sampling: _sampling == r.id,
      loading: _sampling == r.id && _loading,
      onSample: () => _toggleSample(r),
      onFavorite: () =>
          ref.read(mushafReciterFavoritesProvider.notifier).toggle(r.id),
      onTap: () => Navigator.of(context).pop(r),
    );

    return MushafSheet(
      fill: true,
      padded: false,
      title: context.l10n.qReciter,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          context.insets.md,
          0,
          context.insets.md,
          context.insets.md,
        ),
        children: [
          if (favorites.isNotEmpty) ...[
            _Section(palette: palette, title: context.l10n.qFavourites),
            for (final r in favorites) row(r),
            _Section(palette: palette, title: context.l10n.qAllReciters),
          ],
          for (final r in others) row(r),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.palette, required this.title});

  final MushafPalette palette;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, context.insets.sm, 4.w, 4.h),
      child: Text(
        title,
        style: context.textStyles.labelLarge?.copyWith(
          color: palette.inkMuted,
          fontWeight: FontWeight.w600,
        ),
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

/// One reciter on one quiet line: the initial (a tick when chosen), name
/// and style, a sample to hear the voice, and a star for the favourites.
class _ReciterRow extends StatelessWidget {
  const _ReciterRow({
    required this.palette,
    required this.reciter,
    required this.selected,
    required this.favorite,
    required this.sampling,
    required this.loading,
    required this.onSample,
    required this.onFavorite,
    required this.onTap,
  });

  final MushafPalette palette;
  final MushafReciter reciter;
  final bool selected;
  final bool favorite;
  final bool sampling;
  final bool loading;
  final VoidCallback onSample;
  final VoidCallback onFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.lg);

    return Material(
      color: selected
          ? palette.brand.withValues(alpha: 0.1)
          : Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
          child: Row(
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? palette.brand
                      : palette.brand.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: selected
                    ? AppIcon(
                        HugeIcons.strokeRoundedTick02,
                        size: 18.sp,
                        color: palette.onBrand,
                      )
                    : Text(
                        _initial(reciter.displayName),
                        style: context.textStyles.titleSmall?.copyWith(
                          color: palette.brand,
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
                      reciter.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleSmall?.copyWith(
                        color: palette.ink,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.w600,
                      ),
                    ),
                    Text(
                      reciter.styleLabel,
                      style: context.textStyles.labelSmall?.copyWith(
                        color: palette.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: sampling ? context.l10n.qStopSample : context.l10n.qListenToASample,
                onPressed: onSample,
                icon: loading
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
                            : HugeIcons.strokeRoundedPlayCircle,
                        size: 22.sp,
                        color: palette.brand,
                      ),
              ),
              IconButton(
                tooltip: favorite
                    ? context.l10n.qRemoveFromFavourites
                    : context.l10n.qAddToFavourites,
                onPressed: onFavorite,
                icon: Icon(
                  favorite ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 24.sp,
                  color: favorite ? palette.accent : palette.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
