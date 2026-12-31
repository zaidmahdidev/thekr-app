import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:just_audio/just_audio.dart';
import 'package:thekr_app/core/services/app_audio.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_word_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_word_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_button.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_mistake.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_mistakes_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/mistakes/mushaf_mistake_sheet.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Information on the selected word, inside the verse sheet (no sheet over
/// the sheet): tabs for meaning, tasreef, i'rab and the ten recitations, a
/// download card when a kind is not on the device yet, and the word's
/// pronunciation.
class MushafWordPanel extends ConsumerStatefulWidget {
  const MushafWordPanel({
    super.key,
    required this.palette,
    required this.word,
    this.wordCount,
    this.onStep,
  });

  final MushafPalette palette;

  /// The selected word, or null (then a hint is shown).
  final MushafWord? word;

  /// Words in the verse, for «الكلمة ٣ من ١٢».
  final int? wordCount;

  /// Moves to the previous (-1) or next (+1) word.
  final ValueChanged<int>? onStep;

  /// The information box keeps this height whatever the content: a long
  /// i'rab scrolls inside it, so the sheet never jumps.
  static double get contentHeight => 140.h;

  @override
  ConsumerState<MushafWordPanel> createState() => _MushafWordPanelState();
}

class _MushafWordPanelState extends ConsumerState<MushafWordPanel> {
  final AudioPlayer _voice = AudioPlayer();
  bool _speaking = false;

  /// Brings back what the word's sound paused (the recitation, the radio).
  void Function()? _resume;

  @override
  void dispose() {
    _resume?.call();
    _voice.dispose();
    super.dispose();
  }

  Future<void> _say(MushafWord word) async {
    setState(() => _speaking = true);
    final resume = await AppAudio.interject();
    _resume = resume;
    try {
      await _voice.setUrl(
        MushafWordEngine.wordAudioUrl(
          surah: word.surah,
          ayah: word.ayah,
          word: word.number,
        ),
      );
      await _voice.play();
    } catch (_) {
      // No connection: the button simply goes back to idle.
    }
    resume();
    if (identical(_resume, resume)) _resume = null;
    if (mounted) setState(() => _speaking = false);
  }

  void _setKind(MushafWordInfoKind kind) {
    ref.read(mushafWordKindProvider.notifier).state = kind;
    CacheHelper.saveData(key: 'mushaf.wordKind', value: kind.index);
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final kind = ref.watch(mushafWordKindProvider);
    final word = widget.word;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Tabs(palette: palette, selected: kind, onSelected: _setKind),
        SizedBox(height: context.insets.sm),
        Container(
          width: double.infinity,
          height: MushafWordPanel.contentHeight,
          padding: EdgeInsets.fromLTRB(
            context.insets.md,
            context.insets.sm,
            context.insets.md,
            context.insets.sm,
          ),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(context.corners.lg),
          ),
          child: word == null
              ? _Hint(palette: palette)
              : _Body(
                  palette: palette,
                  kind: kind,
                  word: word,
                  wordCount: widget.wordCount,
                  onStep: widget.onStep,
                  speaking: _speaking,
                  onSay: () => _say(word),
                ),
        ),
      ],
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.palette,
    required this.selected,
    required this.onSelected,
  });

  final MushafPalette palette;
  final MushafWordInfoKind selected;
  final ValueChanged<MushafWordInfoKind> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(context.corners.lg),
      ),
      child: Row(
        children: [
          for (final k in MushafWordInfoKind.values)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelected(k),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  decoration: BoxDecoration(
                    color: k == selected ? palette.brand : Colors.transparent,
                    borderRadius: BorderRadius.circular(context.corners.md),
                  ),
                  child: Text(
                    k.title,
                    textAlign: TextAlign.center,
                    style: context.textStyles.labelLarge?.copyWith(
                      color: k == selected ? palette.onBrand : palette.ink,
                      fontWeight: k == selected
                          ? FontWeight.bold
                          : FontWeight.w500,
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

class _Hint extends StatelessWidget {
  const _Hint({required this.palette});

  final MushafPalette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIcon(
          HugeIcons.strokeRoundedTouch01,
          size: 20.sp,
          color: palette.inkMuted,
        ),
        SizedBox(width: context.insets.sm),
        Expanded(
          child: Text(
            context.l10n.qTapAnyWordInThe,
            style: context.textStyles.bodyMedium?.copyWith(
              color: palette.inkMuted,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({
    required this.palette,
    required this.kind,
    required this.word,
    required this.wordCount,
    required this.onStep,
    required this.speaking,
    required this.onSay,
  });

  final int? wordCount;
  final ValueChanged<int>? onStep;

  final MushafPalette palette;
  final MushafWordInfoKind kind;
  final MushafWord word;
  final bool speaking;
  final VoidCallback onSay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloading = ref.watch(mushafWordDownloadProvider)[kind];
    final marked = ref.watch(
      mushafMistakesProvider.select(
        (all) => all.containsKey(MushafMistake.keyOf(word.ayahUq, word.number)),
      ),
    );
    final header = Row(
      children: [
        // Reading runs right to left: the previous word is on the right
        // (arrow drawn left, mirrored by AppIcon to point right), the next
        // on the left.
        if (onStep != null)
          _StepButton(
            palette: palette,
            icon: HugeIcons.strokeRoundedArrowLeft01,
            tooltip: context.l10n.qPreviousWord,
            onTap: word.number > 1 ? () => onStep!(-1) : null,
          ),
        Text(
          wordCount == null
              ? context.l10n.wordNumber(AppDigits.of(word.number))
              : context.l10n.wordOf(AppDigits.of(word.number), AppDigits.of(wordCount!)),
          style: context.textStyles.labelMedium?.copyWith(
            color: palette.inkMuted,
          ),
        ),
        if (onStep != null)
          _StepButton(
            palette: palette,
            icon: HugeIcons.strokeRoundedArrowRight01,
            tooltip: context.l10n.qNextWord,
            onTap: wordCount == null || word.number < wordCount!
                ? () => onStep!(1)
                : null,
          ),
        const Spacer(),
        // A teacher's pencil mark on this word (gold once marked).
        IconButton(
          tooltip: marked ? context.l10n.qEditTheMistakeMark : context.l10n.qMarkAMistakeInThis,
          visualDensity: VisualDensity.compact,
          onPressed: () => showMushafMistakeSheet(context, word),
          icon: AppIcon(
            HugeIcons.strokeRoundedPencil,
            size: 18.sp,
            color: marked ? palette.accent : palette.inkMuted,
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(context.corners.xl),
          onTap: speaking ? null : onSay,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIcon(
                  speaking
                      ? HugeIcons.strokeRoundedVolumeHigh
                      : HugeIcons.strokeRoundedVolumeLow,
                  size: 18.sp,
                  color: palette.brand,
                ),
                SizedBox(width: 4.w),
                Text(
                  context.l10n.qListen2,
                  style: context.textStyles.labelLarge?.copyWith(
                    color: palette.brand,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    if (!MushafWordEngine.isDownloaded(kind)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          SizedBox(height: context.insets.sm),
          Text(
            context.l10n.wordInfoNeedsDownload(kind.title),
            style: context.textStyles.bodyMedium?.copyWith(
              color: palette.ink,
              height: 1.6,
            ),
          ),
          SizedBox(height: context.insets.sm),
          if (downloading != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(context.corners.sm),
              child: LinearProgressIndicator(
                value: downloading == 0 ? null : downloading,
                minHeight: 6.h,
                color: palette.brand,
                backgroundColor: palette.brand.withValues(alpha: 0.15),
              ),
            )
          else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: MushafButton(
                expand: false,
                label: context.l10n.qDownload,
                onPressed: () => downloadMushafWordKind(
                  ProviderScope.containerOf(context, listen: false),
                  kind,
                ),
                icon: HugeIcons.strokeRoundedDownload04,
              ),
            ),
        ],
      );
    }

    final info = ref.watch(
      mushafWordInfoProvider((
        kind: kind,
        surah: word.surah,
        ayah: word.ayah,
        word: word.number,
      )),
    );

    final base = context.textStyles.bodyLarge!.copyWith(
      color: palette.ink,
      height: 1.8,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        SizedBox(height: 4.h),
        Expanded(
          child: SingleChildScrollView(
            child: info.when(
              loading: () => Padding(
                padding: EdgeInsets.symmetric(vertical: context.insets.sm),
                child: LinearProgressIndicator(
                  minHeight: 2,
                  color: palette.brand,
                  backgroundColor: Colors.transparent,
                ),
              ),
              error: (_, _) => Text(context.l10n.qCouldNotShowThisInformation, style: base),
              data: (data) => data == null || data.content.trim().isEmpty
                  ? Text(
                      context.l10n.wordInfoNone(kind.title),
                      style: base.copyWith(color: palette.inkMuted),
                    )
                  : SelectableText.rich(
                      MushafWordEngine.contentSpan(
                        data.content,
                        base: base,
                        marked: base.copyWith(
                          color: palette.brand,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A small arrow of the word header; dimmed at either end of the verse.
class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.palette,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final MushafPalette palette;
  final AppIconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      icon: AppIcon(
        icon,
        size: 18.sp,
        color: onTap == null
            ? palette.inkMuted.withValues(alpha: 0.3)
            : palette.brand,
      ),
    );
  }
}
