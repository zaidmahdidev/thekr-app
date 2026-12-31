import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Search box of the reader sheets: a soft filled pill with a clear button
/// that appears only while there is text.
class MushafSheetSearchField extends StatelessWidget {
  const MushafSheetSearchField({
    super.key,
    required this.controller,
    required this.palette,
    required this.hint,
    required this.onChanged,
    this.focusNode,
    this.autofocus = false,
    this.onSubmitted,
    this.compact = false,
  });

  final TextEditingController controller;
  final MushafPalette palette;
  final String hint;
  final ValueChanged<String> onChanged;
  final FocusNode? focusNode;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;

  /// Smaller variant for the inline verse picker.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.corners.lg);
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide.none,
    );
    final textStyle =
        (compact ? context.textStyles.bodyMedium : context.textStyles.bodyLarge)
            ?.copyWith(color: palette.ink);

    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      textDirection: TextDirection.rtl,
      cursorColor: palette.brand,
      style: textStyle,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: palette.card,
        hintText: hint,
        hintStyle: textStyle?.copyWith(color: palette.inkMuted),
        contentPadding: EdgeInsets.symmetric(
          horizontal: context.insets.md,
          vertical: compact ? 10.h : 13.h,
        ),
        prefixIcon: Padding(
          padding: EdgeInsetsDirectional.only(
            start: context.insets.md,
            end: context.insets.sm,
          ),
          child: AppIcon(
            HugeIcons.strokeRoundedSearch01,
            size: compact ? 18.sp : 20.sp,
            color: palette.inkMuted,
          ),
        ),
        prefixIconConstraints: const BoxConstraints(),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    key: const ValueKey('clear'),
                    tooltip: context.l10n.qClear,
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                    icon: AppIcon(
                      HugeIcons.strokeRoundedCancelCircle,
                      size: compact ? 18.sp : 20.sp,
                      color: palette.inkMuted,
                    ),
                  ),
          ),
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(
            color: palette.brand.withValues(alpha: 0.6),
            width: 1.2,
          ),
        ),
      ),
    );
  }
}
