import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/services/share_service.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/utils/constants/app_icons.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/core/widgets/toast_utils.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tafsir_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tafsir_provider.dart';

/// Books the user folded in the tafsir reader; they stay folded from verse
/// to verse while reading.
final mushafFoldedBooksProvider = StateProvider<Set<String>>((ref) => const {});

/// One book's tafsir of a verse: a header (book, copy, share, fold) over the
/// text.
class MushafTafsirCard extends ConsumerWidget {
  const MushafTafsirCard({
    super.key,
    required this.palette,
    required this.source,
    required this.ayah,
  });

  final MushafPalette palette;
  final MushafTafsirSource source;
  final MushafAyah ayah;

  String _reference() {
    final surah = MushafEngine.surah(ayah.surah)?.plainName ?? '';
    return '[$surah: ${AppDigits.of(ayah.number)}] — ${source.name}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folded = ref.watch(
      mushafFoldedBooksProvider.select((s) => s.contains(source.id)),
    );
    final size = ref.watch(mushafTafsirFontsProvider.select((f) => f.tafsir));
    final text = ref.watch(
      mushafTafsirTextProvider((
        source: source,
        surah: ayah.surah,
        ayah: ayah.number,
      )),
    );
    final value = text.value;

    void fold() {
      final set = {...ref.read(mushafFoldedBooksProvider)};
      folded ? set.remove(source.id) : set.add(source.id);
      ref.read(mushafFoldedBooksProvider.notifier).state = set;
    }

    Widget action(AppIconData icon, String tip, VoidCallback? onTap) {
      return IconButton(
        tooltip: tip,
        visualDensity: VisualDensity.compact,
        onPressed: onTap,
        icon: AppIcon(icon, size: 18.sp, color: palette.inkMuted),
      );
    }

    return Container(
      margin: EdgeInsets.only(bottom: context.insets.sm),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: fold,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(context.corners.lg),
              bottom: Radius.circular(folded ? context.corners.lg : 0),
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: context.insets.md,
                end: 4.w,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      source.name,
                      style: context.textStyles.labelLarge?.copyWith(
                        color: palette.brand,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  action(
                    HugeIcons.strokeRoundedCopy01,
                    'نسخ',
                    value == null
                        ? null
                        : () {
                            Clipboard.setData(
                              ClipboardData(text: '$value\n${_reference()}'),
                            );
                            showToast(text: 'تم نسخ التفسير');
                          },
                  ),
                  action(
                    AppIcons.share,
                    'مشاركة',
                    value == null
                        ? null
                        : () => ShareService.shareAsText(
                            context,
                            '﴿${ayah.text}﴾\n\n$value',
                            _reference(),
                          ),
                  ),
                  AnimatedRotation(
                    turns: folded ? -0.25 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: AppIcon(
                      HugeIcons.strokeRoundedArrowDown01,
                      size: 20.sp,
                      color: palette.inkMuted,
                    ),
                  ),
                  SizedBox(width: 8.w),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: folded
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: EdgeInsets.fromLTRB(
                      context.insets.md,
                      0,
                      context.insets.md,
                      context.insets.md,
                    ),
                    child: text.when(
                      loading: () => LinearProgressIndicator(
                        minHeight: 2,
                        color: palette.brand,
                        backgroundColor: Colors.transparent,
                      ),
                      error: (_, _) => _Muted(
                        palette: palette,
                        text: 'تعذّر قراءة هذا التفسير',
                      ),
                      data: (v) => v == null
                          ? _Muted(
                              palette: palette,
                              text: 'لا يوجد تفسير لهذه الآية في هذا الكتاب',
                            )
                          : SelectableText(
                              v,
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.justify,
                              style: context.textStyles.bodyLarge?.copyWith(
                                color: palette.ink,
                                fontSize: size.sp,
                                height: 1.9,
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

class _Muted extends StatelessWidget {
  const _Muted({required this.palette, required this.text});

  final MushafPalette palette;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.textStyles.bodyMedium?.copyWith(color: palette.inkMuted),
    );
  }
}
