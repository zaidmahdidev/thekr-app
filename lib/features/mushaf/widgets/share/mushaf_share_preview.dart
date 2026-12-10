import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/share/mushaf_share_card.dart';
import 'package:thekr_app/features/mushaf/widgets/share/mushaf_share_content.dart';

/// Every image of the share side by side: swipe to see each one; dots show
/// how many there are.
class MushafShareImagePreview extends StatefulWidget {
  const MushafShareImagePreview({
    super.key,
    required this.palette,
    required this.content,
    required this.fontSize,
    required this.signature,
  });

  final MushafPalette palette;
  final MushafShareContent content;
  final double fontSize;
  final bool signature;

  @override
  State<MushafShareImagePreview> createState() =>
      _MushafShareImagePreviewState();
}

class _MushafShareImagePreviewState extends State<MushafShareImagePreview> {
  final PageController _controller = PageController(viewportFraction: 0.9);
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final parts = widget.content.imageParts(fontSize: widget.fontSize);
    final index = _index.clamp(0, parts.length - 1);

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _controller,
            itemCount: parts.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(context.corners.lg),
                    boxShadow: context.shadows.medium,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(context.corners.lg),
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: MushafShareCard(
                        content: parts[i],
                        palette: palette,
                        fontSize: widget.fontSize,
                        signature: widget.signature,
                        part: parts.length > 1
                            ? '${AppDigits.of(i + 1)}/${AppDigits.of(parts.length)}'
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (parts.length > 12)
          Padding(
            padding: EdgeInsets.only(top: 6.h),
            child: Text(
              '${AppDigits.of(index + 1)} / ${AppDigits.of(parts.length)}',
              style: context.textStyles.labelMedium?.copyWith(
                color: palette.inkMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        else if (parts.length > 1)
          Padding(
            padding: EdgeInsets.only(top: 6.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < parts.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: EdgeInsets.symmetric(horizontal: 3.w),
                    width: i == index ? 16.w : 6.w,
                    height: 6.w,
                    decoration: BoxDecoration(
                      color: i == index
                          ? palette.brand
                          : palette.brand.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(context.corners.sm),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The message as it will be sent, scrollable inside the preview area.
class MushafShareTextPreview extends StatelessWidget {
  const MushafShareTextPreview({
    super.key,
    required this.palette,
    required this.text,
  });

  final MushafPalette palette;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.insets.md),
      decoration: BoxDecoration(
        color: palette.page,
        borderRadius: BorderRadius.circular(context.corners.lg),
        border: Border.all(color: palette.frame.withValues(alpha: 0.15)),
      ),
      child: SelectableText(
        text,
        textDirection: TextDirection.rtl,
        style: context.textStyles.bodyMedium?.copyWith(
          color: palette.ink,
          height: 1.8,
        ),
      ),
    );
  }
}
