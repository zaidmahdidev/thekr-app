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
import 'package:thekr_app/features/mushaf/engine/mushaf_tafsir_quotes.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tafsir_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_span_chip.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_text.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// One book's tafsir of a verse: a header (book, copy, share) over the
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
    final size = ref.watch(mushafTafsirFontsProvider.select((f) => f.tafsir));
    final text = ref.watch(
      mushafTafsirTextProvider((
        source: source,
        surah: ayah.surah,
        ayah: ayah.number,
      )),
    );
    final span = mushafTafsirSpanLabel(
      ref
          .watch(
            mushafTafsirSpanProvider((
              source: source,
              surah: ayah.surah,
              ayah: ayah.number,
            )),
          )
          .value,
    );
    final showChains = ref.watch(mushafShowChainsProvider);
    final raw = text.value;
    final value = raw == null ? null : MushafTafsirQuotes.plain(raw);

    Widget action(AppIconData icon, String tip, VoidCallback? onTap) {
      return IconButton(
        tooltip: tip,
        visualDensity: VisualDensity.compact,
        onPressed: onTap,
        icon: AppIcon(icon, size: 18.sp, color: palette.inkMuted),
      );
    }

    return Padding(
      padding: EdgeInsets.only(top: context.insets.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: context.insets.lg,
              end: context.insets.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    source.book,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.labelMedium?.copyWith(
                      color: palette.inkMuted,
                    ),
                  ),
                ),
                action(
                  HugeIcons.strokeRoundedCopy01,
                  context.l10n.commonCopy,
                  value == null
                      ? null
                      : () {
                          Clipboard.setData(
                            ClipboardData(text: '$value\n${_reference()}'),
                          );
                          showToast(text: context.l10n.qTafsirCopied);
                        },
                ),
                action(
                  AppIcons.share,
                  context.l10n.commonShare,
                  value == null
                      ? null
                      : () => ShareService.shareAsText(
                          context,
                          '﴿${ayah.text}﴾\n\n$value',
                          _reference(),
                        ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.insets.lg),
            child: text.when(
              loading: () => LinearProgressIndicator(
                minHeight: 2,
                color: palette.brand,
                backgroundColor: Colors.transparent,
              ),
              error: (_, _) =>
                  _Muted(palette: palette, text: context.l10n.qCouldNotReadThisTafsir),
              data: (v) => v == null
                  ? _Muted(
                      palette: palette,
                      text: source.wordMeanings
                          ? context.l10n.qNoUnusualWordsThatNeed
                          : source.reasons
                          ? context.l10n.qAlWahidiMentionsNoReason
                          : context.l10n.qThisBookHasNoTafsir,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (span != null)
                          Padding(
                            padding: EdgeInsets.only(bottom: context.insets.sm),
                            child: MushafTafsirSpanChip(
                              palette: palette,
                              label: span,
                            ),
                          ),
                        MushafTafsirText(
                          wordMeanings: source.wordMeanings,
                          hideChains: source.reasons && !showChains,
                          hadith: source.reasons,
                          text: v,
                          palette: palette,
                          selectable: true,
                          style: context.textStyles.bodyLarge?.copyWith(
                            color: palette.ink,
                            fontSize: size.sp,
                            height: 2.0,
                          ),
                        ),
                        if (source.reasons) ...[
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton(
                              onPressed: () => ref
                                  .read(mushafShowChainsProvider.notifier)
                                  .toggle(),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                foregroundColor: palette.brand,
                              ),
                              child: Text(
                                showChains
                                    ? context.l10n.qHideTheChains
                                    : context.l10n.qShowTheChains,
                              ),
                            ),
                          ),
                          Text(
                            context.l10n.qAlWahidiSNarrationsWith,
                            style: context.textStyles.labelSmall?.copyWith(
                              color: palette.inkMuted,
                            ),
                          ),
                        ],
                      ],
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
