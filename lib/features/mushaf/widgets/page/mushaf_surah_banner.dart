import 'package:flutter/material.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_banner_painter.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_line_view.dart';

/// The decorated banner with the surah name at the start of a surah, in page
/// units. It takes one line slot of the page but draws a little inside it,
/// so it breathes against the basmala under it. Tapping it opens the
/// surah's information.
class MushafSurahBanner extends StatelessWidget {
  const MushafSurahBanner({
    super.key,
    required this.surah,
    required this.palette,
    this.onTap,
  });

  final int surah;
  final MushafPalette palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const slot = kMushafBaseFontSize * kMushafLineHeight;
    const name = TextStyle(
      fontFamily: MushafAssets.surahNameFont,
      package: MushafAssets.package,
      fontSize: kMushafBaseFontSize * 1.18,
      height: 1.2,
    );
    final banner = SizedBox(
      height: slot,
      child: Padding(
        padding: const EdgeInsets.only(top: slot * 0.06, bottom: slot * 0.16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: MushafBannerPainter(
                  frame: palette.frame,
                  brand: palette.brand,
                  accent: palette.accent,
                  page: palette.page,
                ),
              ),
            ),
            // The name, large and bold so it reads easily for everyone:
            // the calligraphy font has one weight, so it is thickened by
            // drawing an outline of the same ink under it.
            Text(
              '$surah',
              textAlign: TextAlign.center,
              style: name.copyWith(
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 1.0
                  ..strokeJoin = StrokeJoin.round
                  ..color = palette.ink,
              ),
            ),
            Text(
              '$surah',
              textAlign: TextAlign.center,
              style: name.copyWith(color: palette.ink),
            ),
          ],
        ),
      ),
    );
    if (onTap == null) return banner;
    return Semantics(
      button: true,
      label: 'معلومات السورة',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          onTap!();
        },
        child: banner,
      ),
    );
  }
}
