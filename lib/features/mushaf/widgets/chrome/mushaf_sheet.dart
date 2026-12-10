import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet_header.dart';

/// Opens a reader sheet. Every sheet of the reader goes through here, so
/// they all open, dim the page and close the same way.
Future<T?> showMushafModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.32),
    elevation: 0,
    builder: builder,
  );
}

/// The one frame of every reader sheet: the reading theme's surface,
/// rounded on top, the same header (handle, title, close), the body, and an
/// optional footer pinned at the bottom (the main action). It rises above
/// the keyboard and keeps clear of the system bar.
///
/// [fill] sheets take most of the screen and their [child] scrolls itself
/// (lists, pages); other sheets are as tall as their content, which scrolls
/// when it does not fit.
class MushafSheet extends ConsumerWidget {
  const MushafSheet({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.actions = const [],
    this.footer,
    this.fill = false,
    this.padded = true,
    this.reserveBottom = true,
  });

  /// Room under the body for the system bar; off when the body ends with
  /// its own pinned bar that already keeps clear of it.
  final bool reserveBottom;

  final Widget child;
  final String? title;
  final String? subtitle;

  /// Buttons in the header, before the close button.
  final List<Widget> actions;

  /// Main action, pinned under the body.
  final Widget? footer;
  final bool fill;

  /// Side margins around the body (off for edge-to-edge lists).
  final bool padded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(mushafPaletteProvider);
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final bottomInset = media.padding.bottom;
    final side = padded ? context.insets.md : 0.0;

    final body = Padding(
      padding: EdgeInsets.symmetric(horizontal: side),
      child: child,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          height: fill ? media.size.height * 0.9 : null,
          constraints: BoxConstraints(maxHeight: media.size.height * 0.92),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(context.corners.xl),
            ),
            boxShadow: context.shadows.medium,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MushafSheetHeader(
                  palette: palette,
                  title: title,
                  subtitle: subtitle,
                  actions: actions,
                ),
                if (fill)
                  Expanded(child: body)
                else
                  Flexible(child: SingleChildScrollView(child: body)),
                if (footer != null)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      context.insets.md,
                      context.insets.sm,
                      context.insets.md,
                      context.insets.md + (keyboard > 0 ? 0 : bottomInset),
                    ),
                    child: footer,
                  )
                else if (reserveBottom)
                  SizedBox(
                    height:
                        context.insets.md + (keyboard > 0 ? 0 : bottomInset),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
