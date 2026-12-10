import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';

/// The frame of the surah banner: quran_library's banner artwork (a band
/// with an interlaced geometric knot at each end, a long cartouche, and gold
/// finials), recoloured for the reading theme. Its three colours become the
/// theme's: the band [MushafPalette.brand], the knot's cut lines and the
/// cartouche the [MushafPalette.page], the finials [MushafPalette.accent].
///
/// Each theme's picture is decoded once and kept, so the banner draws in the
/// same frame it is built (pages, and images captured for sharing).
class MushafBannerArt extends StatefulWidget {
  const MushafBannerArt({super.key, required this.palette});

  final MushafPalette palette;

  /// Decodes the picture for [palette] ahead of time (the reader calls it
  /// as it opens), so the first banner shows at once.
  static Future<void> preload(MushafPalette palette) => _load(palette);

  /// Touches of the Madinah Mushaf's title frame, drawn over the artwork in
  /// its own units (373 × 39): a fine double rule round the whole banner,
  /// and a gold line inside the cartouche, round the name.
  static void paintTouches(Canvas canvas, MushafPalette palette) {
    Paint rule(double width, Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeJoin = StrokeJoin.round
      ..color = color;

    canvas.drawRect(
      const Rect.fromLTWH(0.6, 0.6, 371.8, 37.8),
      rule(1.1, palette.frame),
    );
    canvas.drawRect(
      const Rect.fromLTWH(2.6, 2.6, 367.8, 33.8),
      rule(0.45, palette.frame.withValues(alpha: 0.7)),
    );

    // The artwork's cartouche is the hexagon (93,19)–(108.5,3)–(268.5,3)–
    // (282,19)–(267.5,36)–(109,36); this line runs just inside it.
    final inner = Path()
      ..moveTo(97.2, 19.07)
      ..lineTo(110.4, 5.3)
      ..lineTo(266.6, 5.3)
      ..lineTo(277.8, 19.07)
      ..lineTo(265.6, 33.7)
      ..lineTo(110.9, 33.7)
      ..close();
    canvas.drawPath(inner, rule(0.6, palette.accent));
  }

  static String? _source;
  static final _pictures = <String, PictureInfo>{};
  static final _loading = <String, Future<PictureInfo>>{};

  static String _hex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  static String _keyOf(MushafPalette p) =>
      '${_hex(p.brand)}${_hex(p.page)}${_hex(p.accent)}';

  static Future<PictureInfo> _load(MushafPalette palette) {
    final key = _keyOf(palette);
    final done = _pictures[key];
    if (done != null) return Future.value(done);
    return _loading[key] ??= () async {
      final source = _source ??= await rootBundle.loadString(
        MushafAssets.surahBanner,
      );
      final svg = source
          .replaceAll('#008080', _hex(palette.brand))
          .replaceAll('#1E1E1E', _hex(palette.page))
          .replaceAll('#CDAD80', _hex(palette.accent));
      final info = await vg.loadPicture(SvgStringLoader(svg), null);
      _pictures[key] = info;
      _loading.remove(key);
      return info;
    }();
  }

  @override
  State<MushafBannerArt> createState() => _MushafBannerArtState();
}

class _MushafBannerArtState extends State<MushafBannerArt> {
  @override
  void initState() {
    super.initState();
    _ensure();
  }

  @override
  void didUpdateWidget(MushafBannerArt old) {
    super.didUpdateWidget(old);
    if (old.palette != widget.palette) _ensure();
  }

  void _ensure() {
    final key = MushafBannerArt._keyOf(widget.palette);
    if (MushafBannerArt._pictures.containsKey(key)) return;
    MushafBannerArt._load(widget.palette).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final info =
        MushafBannerArt._pictures[MushafBannerArt._keyOf(widget.palette)];
    if (info == null) return const SizedBox.expand();
    return CustomPaint(
      painter: _ArtPainter(info, widget.palette),
      size: Size.infinite,
    );
  }
}

/// Stretches the artwork over the banner's box.
class _ArtPainter extends CustomPainter {
  _ArtPainter(this.info, this.palette);

  final PictureInfo info;
  final MushafPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / info.size.width, size.height / info.size.height);
    canvas.drawPicture(info.picture);
    MushafBannerArt.paintTouches(canvas, palette);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ArtPainter old) =>
      old.info != info || old.palette != palette;
}
