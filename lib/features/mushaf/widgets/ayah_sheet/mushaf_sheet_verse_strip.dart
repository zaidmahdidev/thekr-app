import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_word_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_mistake.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_mistakes_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/mistakes/mushaf_pencil.dart';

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

class _MushafSheetVerseStripState extends ConsumerState<MushafSheetVerseStrip>
    with SingleTickerProviderStateMixin {
  final _keys = <int, GlobalKey>{};
  final _scroll = ScrollController();

  /// Gliding pace, in logical pixels a second.
  static const _pace = 50.0;

  /// Moves the verse on a little every frame; stopped by a touch.
  late final Ticker _glide = createTicker(_onGlide);
  Duration _last = Duration.zero;

  GlobalKey _keyOf(int word) => _keys.putIfAbsent(word, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    // Opened on a word inside the verse (the one long-pressed): show it,
    // and do not glide away from it.
    final start = widget.selectedWord;
    if (start != null && start > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showFirst(start));
      return;
    }
    // A verse longer than the strip glides on to its end once, so it can be
    // read whole without swiping; a touch stops it at once.
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted || !_scroll.hasClients) return;
      if (_scroll.position.maxScrollExtent < 24) return;
      _glide.start();
    });
  }

  /// One even pace to the very end. The end is read again every frame: the
  /// list lays its words out as they come, so the end known at the start
  /// is only an estimate.
  void _onGlide(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (!_scroll.hasClients) return _stopGlide();
    final position = _scroll.position;
    final next = position.pixels + dt * _pace;
    if (next >= position.maxScrollExtent) {
      _scroll.jumpTo(position.maxScrollExtent);
      return _stopGlide();
    }
    _scroll.jumpTo(next);
  }

  void _stopGlide() {
    if (_glide.isActive) _glide.stop();
  }

  @override
  void dispose() {
    _glide.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(MushafSheetVerseStrip old) {
    super.didUpdateWidget(old);
    if (old.selectedWord != widget.selectedWord) _reveal();
  }

  /// Brings [word] into view at once. The list lays out only the words near
  /// the view, so a far word is first approached by its share of the
  /// length, then centred once it is built.
  void _showFirst(int word) {
    if (!mounted || !_scroll.hasClients) return;
    final target = _keys[word]?.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(target, alignment: 0.5);
      return;
    }
    final count = widget.words.length;
    if (count > 1) {
      _scroll.jumpTo(
        _scroll.position.maxScrollExtent * (word - 1) / (count - 1),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final built = _keys[word]?.currentContext;
      if (mounted && built != null) {
        Scrollable.ensureVisible(built, alignment: 0.5);
      }
    });
  }

  void _reveal() {
    final word = widget.selectedWord;
    if (word == null) return;
    _stopGlide();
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
    final mistakes = ref.watch(mushafVisibleMistakesProvider);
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
        child: Listener(
          onPointerDown: (_) => _stopGlide(),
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
                    mistake:
                        mistakes[MushafMistake.keyOf(
                          w.word.ayahUq,
                          w.word.number,
                        )],
                    onTap: () => widget.onWord(w.word),
                  ),
                ),
            ],
          ),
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
    required this.mistake,
    required this.onTap,
  });

  final MushafWord word;
  final String fontFamily;
  final MushafPalette palette;
  final bool selected;

  /// Its pencil mark, if a mistake is marked on it.
  final MushafMistake? mistake;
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
        child: _text(),
      ),
    );
  }

  Widget _text() {
    final style = TextStyle(
      fontFamily: fontFamily,
      fontSize: 28.sp,
      height: 1.7,
      color: palette.ink,
    );
    final number = TextStyle(
      fontFamily: MushafAssets.ayahNumberFont,
      package: MushafAssets.package,
      fontSize: 30.sp,
      color: palette.brand,
    );
    final m = mistake;
    if (m == null) {
      return Text.rich(
        TextSpan(
          children: [
            TextSpan(text: word.glyphs),
            if (word.isAyahEnd)
              TextSpan(
                text: MushafAssets.ayahNumberGlyphs(word.ayah),
                style: number,
              ),
          ],
        ),
        textDirection: TextDirection.rtl,
        style: style,
      );
    }
    // A marked word: its letters carry the pencil mark, the verse number
    // after it not.
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.rtl,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        MushafPencilMark(
          mistake: m,
          color: palette.ink.withValues(alpha: 0.55),
          child: Text(
            word.glyphs,
            textDirection: TextDirection.rtl,
            style: style,
          ),
        ),
        if (word.isAyahEnd)
          Text(
            MushafAssets.ayahNumberGlyphs(word.ayah),
            style: number.copyWith(height: 1.7),
          ),
      ],
    );
  }
}
