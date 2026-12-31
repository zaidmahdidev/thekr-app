import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_collection.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_collections_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_collection_chip.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_collection_color_picker.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_collection_kind_card.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Opens the "new collection" dialog (or "edit" for [editing]) and returns
/// the saved collection, or null when the user closed it.
Future<MushafCollection?> showNewCollectionDialog(
  BuildContext context, {
  MushafCollection? editing,
}) {
  return showGeneralDialog<MushafCollection>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.commonClose,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, _, _) => MushafNewCollectionDialog(editing: editing),
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Type (multiple / single), colour and name of a collection, with a live
/// preview of the chip it will make.
class MushafNewCollectionDialog extends ConsumerStatefulWidget {
  const MushafNewCollectionDialog({super.key, this.editing});

  final MushafCollection? editing;

  @override
  ConsumerState<MushafNewCollectionDialog> createState() =>
      _MushafNewCollectionDialogState();
}

class _MushafNewCollectionDialogState
    extends ConsumerState<MushafNewCollectionDialog> {
  static const int maxName = 24;

  late final TextEditingController _name;
  late MushafCollectionKind _kind;
  late int _color;
  String? _error;

  bool get _editing => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _name = TextEditingController(text: e?.name ?? '');
    _kind = e?.kind ?? MushafCollectionKind.multiple;
    _color = e?.colorValue ?? _freshColor();
  }

  /// The first colour no collection uses yet, so new ones look distinct.
  int _freshColor() {
    final used = ref
        .read(mushafCollectionsProvider)
        .map((c) => c.colorValue)
        .toSet();
    for (final c in MushafCollectionColors.all) {
      if (!used.contains(c.color.toARGB32())) return c.color.toARGB32();
    }
    return MushafCollectionColors.green.color.toARGB32();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  List<String> get _suggestions => _kind == MushafCollectionKind.multiple
      ? [context.l10n.qReflection, context.l10n.collectionPresetMemorise, context.l10n.qReview, context.l10n.qDuas]
      : [context.l10n.qIReachedHere, context.l10n.qTodaySPortion, context.l10n.qKhatma2];

  /// A set holding many verses cannot become a single mark without losing
  /// verses, so its type is locked.
  bool get _kindLocked => (widget.editing?.entries.length ?? 0) > 1;

  String? _validate(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return context.l10n.qWriteANameForThe;
    final taken = ref
        .read(mushafCollectionsProvider)
        .any((c) => c.id != widget.editing?.id && c.name.trim() == clean);
    if (taken) return context.l10n.qYouAlreadyHaveACollection;
    return null;
  }

  void _submit() {
    final error = _validate(_name.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final notifier = ref.read(mushafCollectionsProvider.notifier);
    final name = _name.text.trim();
    MushafCollection? result;
    final e = widget.editing;
    if (e == null) {
      result = notifier.create(name: name, colorValue: _color, kind: _kind);
    } else {
      if (e.name != name) notifier.rename(e.id, name);
      if (e.colorValue != _color) notifier.recolor(e.id, _color);
      if (e.kind != _kind) notifier.setKind(e.id, _kind);
      result = notifier.byId(e.id);
    }
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final color = Color(_color);
    final name = _name.text.trim();
    final valid = name.isNotEmpty;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(
          horizontal: context.insets.lg,
          vertical: context.insets.lg,
        ),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.corners.xl),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 420.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header in the collection colour, so the choice is felt at once.
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                padding: EdgeInsetsDirectional.only(
                  start: context.insets.md,
                  end: 4.w,
                  top: 6.h,
                  bottom: 6.h,
                ),
                color: Color.lerp(palette.brand, color, 0.55),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _editing ? context.l10n.qEditCollection : context.l10n.qNewCollection,
                        style: context.textStyles.titleMedium?.copyWith(
                          color: palette.onBrand,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.commonClose,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: AppIcon(
                        HugeIcons.strokeRoundedCancel01,
                        size: 22.sp,
                        color: palette.onBrand,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(context.insets.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 160),
                          child: MushafCollectionChip(
                            key: ValueKey('$name$_color'),
                            name: valid ? name : context.l10n.qCollectionName,
                            color: color,
                            active: true,
                            palette: palette,
                          ),
                        ),
                      ),
                      SizedBox(height: context.insets.md),
                      _label(context, palette.inkMuted, context.l10n.qType),
                      Row(
                        children: [
                          for (final k in MushafCollectionKind.values) ...[
                            if (k != MushafCollectionKind.values.first)
                              SizedBox(width: context.insets.sm),
                            Expanded(
                              child: MushafCollectionKindCard(
                                kind: k,
                                selected: _kind == k,
                                color: color,
                                palette: palette,
                                onTap: _kindLocked && _kind != k
                                    ? null
                                    : () {
                                        if (_kind == k) return;
                                        setState(() => _kind = k);
                                      },
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: context.insets.sm),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(
                          _kindLocked
                              ? context.l10n.kindLocked(_kind.description)
                              : _kind.description,
                          key: ValueKey(_kind),
                          textAlign: TextAlign.center,
                          style: context.textStyles.bodySmall?.copyWith(
                            color: palette.inkMuted,
                            height: 1.6,
                          ),
                        ),
                      ),
                      SizedBox(height: context.insets.md),
                      _label(context, palette.inkMuted, context.l10n.qColour),
                      MushafCollectionColorPicker(
                        value: _color,
                        palette: palette,
                        onChanged: (v) => setState(() => _color = v),
                      ),
                      SizedBox(height: context.insets.md),
                      _label(context, palette.inkMuted, context.l10n.qCollectionName),
                      TextField(
                        controller: _name,
                        maxLength: maxName,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        onChanged: (_) => setState(() => _error = null),
                        cursorColor: color,
                        style: context.textStyles.bodyLarge?.copyWith(
                          color: palette.ink,
                        ),
                        buildCounter:
                            (
                              _, {
                              required currentLength,
                              required isFocused,
                              maxLength,
                            }) => Text(
                              '${AppDigits.of(currentLength)}/${AppDigits.of(maxLength ?? maxName)}',
                              style: context.textStyles.labelSmall?.copyWith(
                                color: palette.inkMuted,
                              ),
                            ),
                        decoration: InputDecoration(
                          hintText: context.l10n.qEGReflectionMemorising,
                          hintStyle: context.textStyles.bodyMedium?.copyWith(
                            color: palette.inkMuted,
                          ),
                          errorText: _error,
                          errorStyle: context.textStyles.labelSmall?.copyWith(
                            color: context.colors.error,
                          ),
                          filled: true,
                          fillColor: palette.card,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: context.insets.md,
                            vertical: 12.h,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              context.corners.lg,
                            ),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              context.corners.lg,
                            ),
                            borderSide: BorderSide(color: color, width: 1.4),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              context.corners.lg,
                            ),
                            borderSide: BorderSide(color: context.colors.error),
                          ),
                        ),
                      ),
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children: [
                          for (final s in _suggestions)
                            ActionChip(
                              label: Text(s),
                              labelStyle: context.textStyles.labelMedium
                                  ?.copyWith(color: palette.ink),
                              backgroundColor: palette.card,
                              side: BorderSide.none,
                              visualDensity: VisualDensity.compact,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  context.corners.xl,
                                ),
                              ),
                              onPressed: () {
                                _name.text = s;
                                _name.selection = TextSelection.collapsed(
                                  offset: s.length,
                                );
                                setState(() => _error = null);
                              },
                            ),
                        ],
                      ),
                      SizedBox(height: context.insets.lg),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 48.h,
                        decoration: BoxDecoration(
                          color: valid
                              ? palette.brand
                              : palette.brand.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(
                            context.corners.lg,
                          ),
                          boxShadow: valid ? context.shadows.low : null,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _submit,
                            borderRadius: BorderRadius.circular(
                              context.corners.lg,
                            ),
                            child: Center(
                              child: Text(
                                context.l10n.qOk,
                                style: context.textStyles.titleSmall?.copyWith(
                                  color: palette.onBrand,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(BuildContext context, Color color, String text) => Padding(
    padding: EdgeInsets.only(bottom: context.insets.sm),
    child: Text(
      text,
      style: context.textStyles.labelLarge?.copyWith(
        color: color,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
