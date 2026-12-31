import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_search_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_ayah_picker_row.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_sheet_search_field.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_surah_tile.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// The inline «اختر آية» panel under a surah row: a filter box (verse number
/// or words) and the surah's verses.
class MushafAyahPickerPanel extends StatefulWidget {
  const MushafAyahPickerPanel({
    super.key,
    required this.surah,
    required this.palette,
    required this.onAyah,
    this.current,
    this.currentUq,
    this.ayahs,
    this.maxListHeight,
  });

  /// Verses to list instead of [surah]'s, e.g. a recited passage that runs
  /// across surahs; each row then names its surah.
  final List<MushafAyah>? ayahs;

  /// Verse to mark and open on, by its unique number (with [ayahs]).
  final int? currentUq;

  /// Cap on the verse list's height, where room is short (the popup above
  /// the player); otherwise up to six and a half rows.
  final double? maxListHeight;

  /// Verse number to mark and open on.
  final int? current;

  /// The surah listed (ignored when [ayahs] is given).
  final MushafSurah? surah;
  final MushafPalette palette;
  final ValueChanged<MushafAyah> onAyah;

  @override
  State<MushafAyahPickerPanel> createState() => _MushafAyahPickerPanelState();
}

class _MushafAyahPickerPanelState extends State<MushafAyahPickerPanel> {
  static final RegExp _digits = RegExp(r'^\d+$');

  final _controller = TextEditingController();
  final _focus = FocusNode();
  late final List<MushafAyah> _ayahs;
  late final List<String> _norms;
  late List<MushafAyah> _visible;
  late final ScrollController _scroll = ScrollController(
    initialScrollOffset: _startIndex == null
        ? 0
        : ((_startIndex! - 2) * MushafAyahPickerRow.extent).clamp(
            0,
            double.infinity,
          ),
  );

  bool _isCurrent(MushafAyah a) => widget.currentUq != null
      ? a.uq == widget.currentUq
      : a.number == widget.current;

  int? get _startIndex {
    final i = _ayahs.indexWhere(_isCurrent);
    return i < 0 ? null : i;
  }

  /// Rows name their surah when the list runs across surahs.
  late final bool _manySurahs = _ayahs.map((a) => a.surah).toSet().length > 1;

  /// Scrolling past either end of the verses goes on in the list around
  /// the panel (the index's surahs), as one continuous scroll.
  bool _chain(OverscrollNotification n) {
    if (n.depth != 0) return false;
    final outer = Scrollable.maybeOf(context)?.position;
    if (outer == null) return false;
    final target = (outer.pixels + n.overscroll).clamp(
      outer.minScrollExtent,
      outer.maxScrollExtent,
    );
    if (target != outer.pixels) outer.jumpTo(target);
    return true;
  }

  @override
  void initState() {
    super.initState();
    _ayahs =
        widget.ayahs ?? MushafEngine.ayahsOfSurah(widget.surah?.number ?? 1);
    _norms = [for (final a in _ayahs) MushafEngine.plain(a.plain)];
    _visible = _ayahs;
    _focus.addListener(_onFocus);
    // Bring the panel into view once it has grown open.
    Future.delayed(const Duration(milliseconds: 240), _reveal);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onFocus() {
    // The keyboard shrinks the sheet; keep the panel above it.
    if (_focus.hasFocus) {
      Future.delayed(const Duration(milliseconds: 320), _reveal);
    }
  }

  /// Brings the opened verses into view without hiding what they belong
  /// to: the whole surah row with its verses if they fit, else the row at
  /// the top with the verses under it.
  void _reveal() {
    if (!mounted) return;
    BuildContext target = context;
    context.visitAncestorElements((e) {
      if (e.widget is MushafSurahTile) {
        target = e;
        return false;
      }
      return true;
    });
    final box = target.findRenderObject();
    final viewport = Scrollable.maybeOf(context)?.position.viewportDimension;
    final fits =
        box is RenderBox && viewport != null && box.size.height <= viewport;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignmentPolicy: fits
          ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
          : ScrollPositionAlignmentPolicy.explicit,
    );
  }

  void _filter(String raw) {
    final q = MushafSearchText.normalize(raw);
    setState(() {
      if (q.isEmpty) {
        _visible = _ayahs;
      } else if (_digits.hasMatch(q)) {
        _visible = [
          for (final a in _ayahs)
            if ('${a.number}'.startsWith(q)) a,
        ];
      } else {
        _visible = [
          for (var i = 0; i < _ayahs.length; i++)
            if (_norms[i].contains(q)) _ayahs[i],
        ];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final rowExtent = MushafAyahPickerRow.extent;
    final cap = math.max(
      rowExtent * 1.6,
      math.min(rowExtent * 6.5, widget.maxListHeight ?? double.infinity),
    );
    final listHeight = (_visible.length * rowExtent)
        .clamp(rowExtent * 1.6, cap)
        .toDouble();

    return Container(
      margin: EdgeInsets.only(top: 4.h),
      padding: EdgeInsets.all(context.insets.sm),
      decoration: BoxDecoration(
        color: palette.page,
        borderRadius: BorderRadius.circular(context.corners.lg),
        border: Border.all(color: palette.brand.withValues(alpha: 0.15)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MushafSheetSearchField(
            controller: _controller,
            focusNode: _focus,
            palette: palette,
            hint: context.l10n.qVerseNumberOrAWord,
            compact: true,
            onChanged: _filter,
            onSubmitted: (_) {
              if (_visible.length == 1) widget.onAyah(_visible.first);
            },
          ),
          SizedBox(height: 4.h),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            child: SizedBox(
              height: listHeight,
              child: _visible.isEmpty
                  ? Center(
                      child: Text(
                        _ayahs.isEmpty
                            ? context.l10n.qCouldNotLoadTheVerses
                            : context.l10n.qNoVerseWithThisNumber,
                        style: context.textStyles.bodyMedium?.copyWith(
                          color: palette.inkMuted,
                        ),
                      ),
                    )
                  : NotificationListener<OverscrollNotification>(
                      onNotification: _chain,
                      child: ListView.builder(
                        controller: _scroll,
                        // Clamping, so reaching an end reports the overscroll
                        // that [_chain] hands on.
                        physics: const ClampingScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemExtent: rowExtent,
                        itemCount: _visible.length,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        itemBuilder: (context, i) => MushafAyahPickerRow(
                          ayah: _visible[i],
                          palette: palette,
                          selected: _isCurrent(_visible[i]),
                          showSurah: _manySurahs,
                          onTap: () => widget.onAyah(_visible[i]),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
