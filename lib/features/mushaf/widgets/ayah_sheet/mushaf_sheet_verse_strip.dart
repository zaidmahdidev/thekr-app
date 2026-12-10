import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_word_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';

/// The verse on one line of fixed height, in the Mushaf's own glyphs,
/// scrolling sideways: the sheet keeps its size whatever the verse's
/// length. Each word is a target; the chosen one sits on a soft pill and is
/// brought into view whenever it changes (tap, or the panel's arrows). The
/// ends fade, so a longer verse shows there is more of it.
class MushafSheetVerseStrip extends ConsumerStatefulWidget {
  const MushafSheetVerseStrip({
    super.key,
    required this.words,
    required this.palette,
    required this.selectedWord,
    required this.onWord,
  });

  final List<MushafSheetWord> words;
  final MushafPalette palette;

  /// Number of the chosen word.
  final int? selectedWord;
  final ValueChanged<MushafWord> onWord;

  static double get height => 70.h;

  @override
  ConsumerState<MushafSheetVerseStrip> createState() =>
      _MushafSheetVerseStripState();
}

class _MushafSheetVerseStripState extends ConsumerState<MushafSheetVerseStrip> {
  final _keys = <int, GlobalKey>{};
  final _scroll = ScrollController();

  /// Gliding pace, in logical pixels a second.
  static const _pace = 30.0;

  GlobalKey _keyOf(int word) => _keys.putIfAbsent(word, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    // A verse longer than the strip glides on to its end once, so it can be
    // read whole without swiping; a touch stops it at once.
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted || !_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (end < 24) return;
      // One slow, even pace from start to end, whatever the length, so
      // the eye can read along.
      _scroll.animateTo(
        end,
        duration: Duration(milliseconds: (end / _pace * 1000).round()),
        curve: Curves.linear,
      );
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(MushafSheetVerseStrip old) {
    super.didUpdateWidget(old);
    if (old.selectedWord != widget.selectedWord) _reveal();
  }

  void _reveal() {
    final word = widget.selectedWord;
    if (word == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _keys[word]?.currentContext;
      if (target == null || !mounted) return;
      Scrollable.ensureVisible(
        target,
        alignment: 0.5,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final tajweed = ref.watch(mushafSettingsProvider.select((s) => s.tajweed));
    final fade = palette.ink;

    return Container(
      height: MushafSheetVerseStrip.height,
      decoration: BoxDecoration(
        color: palette.page,
        borderRadius: BorderRadius.circular(context.corners.lg),
        border: Border.all(color: palette.frame.withValues(alpha: 0.18)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ShaderMask(
        // Only the mask's alpha counts: the ends fade out.
        shaderCallback: (rect) => LinearGradient(
          colors: [
            fade.withValues(alpha: 0),
            fade,
            fade,
            fade.withValues(alpha: 0),
          ],
          stops: const [0, 0.07, 0.93, 1],
        ).createShader(rect),
        blendMode: BlendMode.dstIn,
        child: ListView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: context.insets.lg),
          children: [
            for (final w in widget.words)
              Center(
                child: _Word(
                  key: _keyOf(w.word.number),
                  word: w.word,
                  fontFamily: MushafEngine.fontFamily(
                    w.page,
                    dark: palette.isDark,
                    tajweed: tajweed,
                  ),
                  palette: palette,
                  selected: w.word.number == widget.selectedWord,
                  onTap: () => widget.onWord(w.word),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Word extends StatelessWidget {
  const _Word({
    super.key,
    required this.word,
    required this.fontFamily,
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final MushafWord word;
  final String fontFamily;
  final MushafPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(horizontal: 5.w),
        decoration: BoxDecoration(
          color: selected ? palette.selection : Colors.transparent,
          borderRadius: BorderRadius.circular(context.corners.md),
        ),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: word.glyphs),
              if (word.isAyahEnd)
                TextSpan(
                  text: MushafAssets.ayahNumberGlyphs(word.ayah),
                  style: TextStyle(
                    fontFamily: MushafAssets.ayahNumberFont,
                    package: MushafAssets.package,
                    fontSize: 30.sp,
                    color: palette.brand,
                  ),
                ),
            ],
          ),
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 28.sp,
            height: 1.7,
            color: palette.ink,
          ),
        ),
      ),
    );
  }
}
