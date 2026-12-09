import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_switch.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/utils/constants/app_icons.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/core/widgets/toast_utils.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tafsir_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tafsir_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_word_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_ayah_picker.dart';
import 'package:thekr_app/features/mushaf/widgets/share/mushaf_share_card.dart';
import 'package:thekr_app/features/mushaf/widgets/share/mushaf_share_content.dart';
import 'package:thekr_app/features/mushaf/widgets/share/mushaf_share_preview.dart';

/// Opens the sharing studio on the verses [fromUq]..[toUq].
Future<void> showMushafShareStudio(
  BuildContext context, {
  required int fromUq,
  int? toUq,
}) {
  return showMushafModal<void>(
    context,
    builder: (_) => MushafShareStudio(fromUq: fromUq, toUq: toUq ?? fromUq),
  );
}

/// Share verses as text or as an image. The preview stays on top (swipe it
/// to see every image); below it the verses, the tafsirs to attach
/// (numbered in the order they are picked) and the options.
class MushafShareStudio extends ConsumerStatefulWidget {
  const MushafShareStudio({
    super.key,
    required this.fromUq,
    required this.toUq,
  });

  final int fromUq;
  final int toUq;

  @override
  ConsumerState<MushafShareStudio> createState() => _MushafShareStudioState();
}

class _MushafShareStudioState extends ConsumerState<MushafShareStudio> {
  late int _from = widget.fromUq;
  late int _to = widget.toUq;
  bool _asImage = true;
  bool _signature = true;
  double _fontSize = 24;
  bool _busy = false;

  /// Ids of the attached tafsirs, in the order the user picked them. A new
  /// list on every change, so the chips always repaint.
  List<String> _books = const [];

  /// Content on screen. The previous one stays visible while the next loads,
  /// so the preview never flashes empty.
  MushafShareContent? _content;
  bool _loading = true;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final request = ++_request;
    setState(() => _loading = true);
    final sources = {
      for (final s in ref.read(mushafTafsirSourcesProvider)) s.id: s,
    };
    final content = await MushafShareContent.load(
      fromUq: _from,
      toUq: _to,
      books: [for (final id in _books) ?sources[id]],
    );
    // A newer request started while this one loaded: drop this result.
    if (!mounted || request != _request) return;
    setState(() {
      _content = content;
      _loading = false;
    });
  }

  String _label(int uq) {
    final a = MushafEngine.ayah(uq);
    if (a == null) return '';
    return '${MushafEngine.surah(a.surah)?.plainName ?? ''} '
        '${AppDigits.of(a.number)}';
  }

  Future<void> _pick({required bool from}) async {
    final picked = await showMushafAyahPicker(
      context,
      initialUq: from ? _from : _to,
      title: from ? 'من آية' : 'إلى آية',
    );
    if (picked == null) return;
    if (from) {
      _from = picked;
      if (_to < _from) _to = _from;
    } else {
      _to = picked;
      if (_to < _from) _from = _to;
    }
    if (_to - _from + 1 > MushafShareContent.maxVerses) {
      _to = _from + MushafShareContent.maxVerses - 1;
      showToast(
        text: 'الحد الأقصى ${MushafShareContent.maxVerses} آية في المشاركة',
        state: ToastStates.WARNING,
      );
    }
    _reload();
  }

  void _toggleBook(String id) {
    _books = _books.contains(id)
        ? [
            for (final b in _books)
              if (b != id) b,
          ]
        : [..._books, id];
    _reload();
  }

  Future<void> _copy() async {
    final content = _content;
    if (content == null || content.isEmpty) return;
    await Clipboard.setData(
      ClipboardData(text: content.toText(signature: _signature)),
    );
    showToast(text: 'تم النسخ');
  }

  Future<void> _share(MushafPalette palette) async {
    final content = _content;
    if (content == null || content.isEmpty || _busy) return;

    if (!_asImage) {
      await SharePlus.instance.share(
        ShareParams(text: content.toText(signature: _signature)),
      );
      return;
    }

    setState(() => _busy = true);
    try {
      final parts = content.imageParts(fontSize: _fontSize);
      // The verses' glyphs and page fonts, ready before anything is drawn.
      await Future.wait([
        for (final v in content.verses)
          ref.read(mushafSheetWordsProvider(v.ayah).future),
      ]);
      final dir = await getTemporaryDirectory();
      final files = <XFile>[];
      for (var i = 0; i < parts.length; i++) {
        if (!mounted) return;
        final bytes = await _capture(
          MushafShareCard(
            content: parts[i],
            palette: palette,
            fontSize: _fontSize,
            signature: _signature,
            part: parts.length > 1
                ? '${AppDigits.of(i + 1)}/${AppDigits.of(parts.length)}'
                : null,
          ),
        );
        if (bytes == null) throw StateError('capture failed');
        final file = File('${dir.path}/quran_share_${i + 1}.png');
        await file.writeAsBytes(bytes);
        files.add(XFile(file.path));
      }
      await SharePlus.instance.share(ShareParams(files: files));
    } catch (e) {
      debugPrint('MushafShareStudio: image failed: $e');
      showToast(text: 'تعذّر إنشاء الصورة', state: ToastStates.ERROR);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Draws [card] in the app's own tree, just off screen, and returns it as
  /// a PNG at 3x. Measuring and painting happen in the same place, with the
  /// same fonts, so the image is exactly what the card lays out (a separate
  /// measuring tree cut the bottom off when the phone's text was larger).
  Future<Uint8List?> _capture(Widget card) async {
    final key = GlobalKey();
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        // Off screen to the side: laid out and painted, never seen.
        left: MediaQuery.sizeOf(context).width + 40,
        top: 0,
        child: RepaintBoundary(
          key: key,
          child: SizedBox(width: kMushafShareWidth, child: card),
        ),
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(entry);
    try {
      // Two frames: one to lay out, one for images and fonts to settle.
      await WidgetsBinding.instance.endOfFrame;
      await Future<void>.delayed(const Duration(milliseconds: 80));
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return data?.buffer.asUint8List();
    } finally {
      entry.remove();
    }
  }

  String get _countLabel {
    final n = _to - _from + 1;
    if (n == 1) return 'آية واحدة';
    if (n == 2) return 'آيتان';
    return '${AppDigits.of(n)} ${n <= 10 ? 'آيات' : 'آية'}';
  }

  String get _shareLabel {
    if (!_asImage) return 'مشاركة كنص';
    final content = _content;
    final n = content == null
        ? 1
        : content.imageParts(fontSize: _fontSize).length;
    return n > 1 ? 'مشاركة ${AppDigits.of(n)} صور' : 'مشاركة كصورة';
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final books = ref
        .watch(mushafTafsirSourcesProvider)
        .where((s) => s.isDownloaded)
        .toList();
    final content = _content;

    return MushafSheet(
      fill: true,
      padded: false,
      reserveBottom: false,
      title: 'مشاركة',
      child: Column(
        children: [
          // Everything scrolls together (mode, preview, options), so nothing
          // is squeezed into a short box on small screens; only the share
          // button stays fixed.
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                context.insets.md,
                0,
                context.insets.md,
                context.insets.md,
              ),
              children: [
                _ModeSwitch(
                  palette: palette,
                  asImage: _asImage,
                  onChanged: (v) => setState(() => _asImage = v),
                ),
                SizedBox(height: context.insets.md),
                if (_loading && content != null)
                  LinearProgressIndicator(
                    minHeight: 2,
                    color: palette.brand,
                    backgroundColor: Colors.transparent,
                  )
                else
                  const SizedBox(height: 2),
                if (content == null)
                  SizedBox(
                    height: 200.h,
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: palette.brand,
                      ),
                    ),
                  )
                else if (_asImage)
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.4,
                    child: MushafShareImagePreview(
                      palette: palette,
                      content: content,
                      fontSize: _fontSize,
                      signature: _signature,
                    ),
                  )
                else
                  MushafShareTextPreview(
                    palette: palette,
                    text: content.toText(signature: _signature),
                  ),
                SizedBox(height: context.insets.md),
                _Group(
                  palette: palette,
                  title: 'الآيات',
                  trailing: _countLabel,
                  child: Row(
                    children: [
                      Expanded(
                        child: _RangeField(
                          palette: palette,
                          title: 'من',
                          value: _label(_from),
                          onTap: () => _pick(from: true),
                        ),
                      ),
                      SizedBox(width: context.insets.sm),
                      Expanded(
                        child: _RangeField(
                          palette: palette,
                          title: 'إلى',
                          value: _label(_to),
                          onTap: () => _pick(from: false),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: context.insets.sm),
                _Group(
                  palette: palette,
                  title: 'التفسير',
                  trailing: _books.isEmpty ? 'بدون' : 'بالترتيب الذي تختاره',
                  child: books.isEmpty
                      ? Text(
                          'حمّل تفسيراً من مكتبة التفاسير ليظهر هنا',
                          style: context.textStyles.bodySmall?.copyWith(
                            color: palette.inkMuted,
                          ),
                        )
                      : _BookChips(
                          palette: palette,
                          books: books,
                          selected: _books,
                          onToggle: _toggleBook,
                        ),
                ),
                SizedBox(height: context.insets.sm),
                _Group(
                  palette: palette,
                  title: 'الخيارات',
                  child: Column(
                    children: [
                      if (_asImage)
                        Row(
                          children: [
                            AppIcon(
                              HugeIcons.strokeRoundedTextFont,
                              size: 18.sp,
                              color: palette.inkMuted,
                            ),
                            Expanded(
                              child: Slider(
                                min: 18,
                                max: 34,
                                divisions: 16,
                                value: _fontSize,
                                activeColor: palette.brand,
                                inactiveColor: palette.brand.withValues(
                                  alpha: 0.2,
                                ),
                                onChanged: (v) => setState(() => _fontSize = v),
                              ),
                            ),
                          ],
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'توقيع التطبيق',
                              style: context.textStyles.titleSmall?.copyWith(
                                color: palette.ink,
                              ),
                            ),
                          ),
                          MushafSwitch(
                            value: _signature,
                            onChanged: (v) => setState(() => _signature = v),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: palette.surface,
              boxShadow: context.shadows.low,
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.all(context.insets.md),
                child: Row(
                  children: [
                    if (!_asImage) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.brand,
                            side: BorderSide(color: palette.brand),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                context.corners.lg,
                              ),
                            ),
                          ),
                          onPressed: _copy,
                          icon: AppIcon(
                            HugeIcons.strokeRoundedCopy01,
                            color: palette.brand,
                          ),
                          label: const Text('نسخ'),
                        ),
                      ),
                      SizedBox(width: context.insets.sm),
                    ],
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.brand,
                          foregroundColor: palette.onBrand,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              context.corners.lg,
                            ),
                          ),
                        ),
                        onPressed: _busy || content == null
                            ? null
                            : () => _share(palette),
                        icon: _busy
                            ? SizedBox.square(
                                dimension: 18.w,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: palette.onBrand,
                                ),
                              )
                            : AppIcon(AppIcons.share, color: palette.onBrand),
                        label: Text(_shareLabel),
                      ),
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

/// A titled card grouping related options.
class _Group extends StatelessWidget {
  const _Group({
    required this.palette,
    required this.title,
    required this.child,
    this.trailing,
  });

  final MushafPalette palette;
  final String title;
  final String? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.insets.md),
      decoration: BoxDecoration(
        color: palette.page,
        borderRadius: BorderRadius.circular(context.corners.lg),
        border: Border.all(color: palette.frame.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: context.textStyles.titleSmall?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (trailing != null)
                Text(
                  trailing!,
                  style: context.textStyles.labelSmall?.copyWith(
                    color: palette.inkMuted,
                  ),
                ),
            ],
          ),
          SizedBox(height: context.insets.sm),
          child,
        ],
      ),
    );
  }
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({
    required this.palette,
    required this.asImage,
    required this.onChanged,
  });

  final MushafPalette palette;
  final bool asImage;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tab(String title, AppIconData icon, bool image) {
      final selected = asImage == image;
      final color = selected ? palette.onBrand : palette.ink;
      return Expanded(
        child: GestureDetector(
          onTap: () {
            onChanged(image);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(vertical: 10.h),
            decoration: BoxDecoration(
              color: selected ? palette.brand : Colors.transparent,
              borderRadius: BorderRadius.circular(context.corners.md),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppIcon(icon, size: 18.sp, color: color),
                SizedBox(width: 6.w),
                Text(
                  title,
                  style: context.textStyles.labelLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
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
          tab('صورة', HugeIcons.strokeRoundedImage02, true),
          tab('نص', HugeIcons.strokeRoundedTextFont, false),
        ],
      ),
    );
  }
}

class _RangeField extends StatelessWidget {
  const _RangeField({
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

/// Downloaded tafsirs as chips; a picked chip shows its place in the order.
class _BookChips extends StatelessWidget {
  const _BookChips({
    required this.palette,
    required this.books,
    required this.selected,
    required this.onToggle,
  });

  final MushafPalette palette;
  final List<MushafTafsirSource> books;
  final List<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: context.insets.sm,
      runSpacing: 6.h,
      children: [
        for (final b in books)
          _BookChip(
            key: ValueKey(b.id),
            palette: palette,
            title: b.name,
            order: selected.indexOf(b.id),
            onTap: () => onToggle(b.id),
          ),
      ],
    );
  }
}

class _BookChip extends StatelessWidget {
  const _BookChip({
    super.key,
    required this.palette,
    required this.title,
    required this.order,
    required this.onTap,
  });

  final MushafPalette palette;
  final String title;

  /// Place in the order (0-based), or -1 when not picked.
  final int order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final on = order != -1;
    return Material(
      color: on ? palette.brand : palette.card,
      borderRadius: BorderRadius.circular(context.corners.xl),
      child: InkWell(
        borderRadius: BorderRadius.circular(context.corners.xl),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (on) ...[
                Container(
                  width: 18.w,
                  height: 18.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.onBrand,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    AppDigits.of(order + 1),
                    style: context.textStyles.labelSmall?.copyWith(
                      color: palette.brand,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 6.w),
              ],
              Text(
                title,
                style: context.textStyles.labelLarge?.copyWith(
                  color: on ? palette.onBrand : palette.ink,
                  fontWeight: on ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
