import 'package:flutter/material.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_line_view.dart';

/// The basmala line above a surah, in page units: always one line, scaled
/// down rather than wrapped.
class MushafBasmalaLine extends StatelessWidget {
  const MushafBasmalaLine({
    super.key,
    required this.surah,
    required this.palette,
  });

  final int surah;
  final MushafPalette palette;

  @override
  Widget build(BuildContext context) {
    const slot = kMushafBaseFontSize * kMushafLineHeight;
    return SizedBox(
      height: slot,
      child: Padding(
        padding: const EdgeInsets.only(top: slot * 0.08),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              MushafAssets.basmalaGlyphs(surah),
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: MushafAssets.basmalaFont,
                package: MushafAssets.package,
                fontSize: kMushafBaseFontSize * 0.95,
                height: 1.2,
                color: palette.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
