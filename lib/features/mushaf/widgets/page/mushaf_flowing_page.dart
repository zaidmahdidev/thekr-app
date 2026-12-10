import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_highlight_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_basmala.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_line_view.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_surah_banner.dart';

/// A page with its text enlarged past the page's own size (pinched in):
/// the same words in the same page font, but flowing onto as many lines as
/// the screen needs, so nothing is cut off and the page scrolls down. The
/// banners and basmala keep their look. A tap is a tap on the page; a long
/// press opens the verse; the verse being recited or chosen is tinted.
class MushafFlowingPage extends ConsumerWidget {
  const MushafFlowingPage({
    super.key,
    required this.layout,
    required this.palette,
    required this.fontFamily,
    required this.scale,
    required this.onTap,
    required this.onLongPressAyah,
    required this.onSurahTap,
  });

  final MushafPageLayout layout;
  final MushafPalette palette;
  final String fontFamily;

  /// Text size relative to the page fitted to the screen (above 1).
  final double scale;
  final VoidCallback onTap;
  final ValueChanged<int> onLongPressAyah;
  final ValueChanged<int> onSurahTap;

  /// The page is laid out about this many base font sizes wide.
  static const _pageWidthInFonts = 17.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final highlight = ref.watch(mushafHighlightProvider);

    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final size = width / _pageWidthInFonts * scale;
        final number = TextStyle(
          fontFamily: MushafAssets.ayahNumberFont,
          package: MushafAssets.package,
          fontSize: size * 1.1,
          color: palette.brand,
        );

        Widget fitted(Widget child) => SizedBox(
          width: width,
          child: FittedBox(
            fit: BoxFit.fitWidth,
            child: SizedBox(
              width: kMushafBaseFontSize * _pageWidthInFonts,
              child: child,
            ),
          ),
        );

        Color? tint(int uq) => highlight.selected.contains(uq)
            ? palette.selection
            : highlight.playing == uq
            ? palette.recitation
            : null;

        final children = <Widget>[];
        var run = <MushafWord>[];
        void flush() {
          if (run.isEmpty) return;
          final words = run;
          children.add(
            Wrap(
              textDirection: TextDirection.rtl,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final w in words)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onTap,
                    onLongPress: () => onLongPressAyah(w.ayahUq),
                    child: Container(
                      color: tint(w.ayahUq),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: w.glyphs),
                            if (w.isAyahEnd)
                              TextSpan(
                                text: MushafAssets.ayahNumberGlyphs(w.ayah),
                                style: number,
                              ),
                          ],
                        ),
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: fontFamily,
                          fontSize: size,
                          height: kMushafLineHeight,
                          color: palette.ink,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
          run = [];
        }

        for (final block in layout.blocks) {
          switch (block) {
            case MushafSurahHeader():
              flush();
              children.add(
                fitted(
                  MushafSurahBanner(
                    surah: block.surah,
                    palette: palette,
                    onTap: () => onSurahTap(block.surah),
                  ),
                ),
              );
            case MushafBasmala():
              flush();
              children.add(
                fitted(MushafBasmalaLine(surah: block.surah, palette: palette)),
              );
            case MushafLine():
              run = [...run, ...block.words];
          }
        }
        flush();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        );
      },
    );
  }
}
