import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_audio_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_page_frame.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_ayah_picker.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_fonts_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_library_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_nav_bar.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_top_bar.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_verse_page.dart';
import 'package:thekr_app/features/mushaf/widgets/ayah_sheet/mushaf_ayah_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_collection_chips.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_note_editor.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// Opens the tafsir reader on [ayahUq]. Completes with the verse the user
/// was on when closing, so the Mushaf can follow.
Future<int?> openMushafTafsir(BuildContext context, int ayahUq) {
  return Navigator.of(context).push<int>(
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) => MushafTafsirScreen(startUq: ayahUq),
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

/// Verse-by-verse tafsir: one verse per page, swipe to the next or previous
/// verse (across surahs), the books on the user's shelf stacked under it.
class MushafTafsirScreen extends ConsumerStatefulWidget {
  const MushafTafsirScreen({super.key, required this.startUq});

  final int startUq;

  @override
  ConsumerState<MushafTafsirScreen> createState() => _MushafTafsirScreenState();
}

class _MushafTafsirScreenState extends ConsumerState<MushafTafsirScreen> {
  static const _total = 6236;

  late final PageController _controller = PageController(
    initialPage: widget.startUq - 1,
  );
  late int _uq = widget.startUq;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int uq, {bool animate = true}) {
    final target = (uq - 1).clamp(0, _total - 1);
    if (animate && (target - (_uq - 1)).abs() <= 1) {
      _controller.animateToPage(
        target,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    } else {
      _controller.jumpToPage(target);
    }
  }

  Future<void> _pick() async {
    final picked = await showMushafAyahPicker(
      context,
      initialUq: _uq,
      title: context.l10n.qGoToVerse,
    );
    if (picked != null) _go(picked, animate: false);
  }

  void _close() => Navigator.of(context).pop(_uq);

  /// The verse's options, as after a long press in the Mushaf: marks,
  /// note, copy, share, listening (no «التفسير»: it is open already).
  void _options(int uq) => showMushafAyahSheet(
    context,
    ayahUqs: [uq],
    hooks: MushafAyahSheetHooks(
      collections: (uqs) => MushafCollectionChips(ayahUqs: uqs),
      onNote: (context, uq) => showMushafNoteEditor(context, uq),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final ayah = MushafEngine.ayah(_uq);
    final surah = ayah == null ? null : MushafEngine.surah(ayah.surah);
    final audio = ref.watch(mushafAudioProvider);
    final hearing = audio.active && audio.currentUq == _uq;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value:
            (palette.isDark
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark)
                .copyWith(statusBarColor: Colors.transparent),
        child: Scaffold(
          backgroundColor: palette.surface,
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: Stack(
              children: [
                Column(
                  children: [
                    MushafTafsirTopBar(
                      palette: palette,
                      title: surah == null ? '' : context.l10n.surahTitle(surah.displayName),
                      subtitle: ayah == null
                          ? ''
                          : context.l10n.verseJuzPage(AppDigits.of(ayah.number), mushafJuzName(ayah.juz), AppDigits.of(ayah.page)),
                      onBack: _close,
                      onFonts: () => showMushafTafsirFonts(context),
                      onOptions: () => _options(_uq),
                    ),
                    Expanded(
                      // A whole number of pixels wide: 6236 pages of a
                      // fractional width add up to a rounding error that
                      // Flutter's checks report (in debug builds).
                      child: LayoutBuilder(
                        builder: (context, box) => Center(
                          child: SizedBox(
                            width: box.maxWidth.floorToDouble(),
                            child: PageView.builder(
                              controller: _controller,
                              itemCount: _total,
                              onPageChanged: (i) {
                                setState(() => _uq = i + 1);
                              },
                              itemBuilder: (context, i) {
                                final a = MushafEngine.ayah(i + 1);
                                if (a == null) return const SizedBox.shrink();
                                return MushafTafsirVersePage(
                                  ayah: a,
                                  palette: palette,
                                  onOpenLibrary: () =>
                                      showMushafTafsirLibrary(context),
                                  onVerseOptions: () => _options(a.uq),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  left: context.insets.md,
                  right: context.insets.md,
                  bottom: context.insets.sm,
                  child: SafeArea(
                    top: false,
                    child: MushafTafsirNavBar(
                      palette: palette,
                      label: surah == null || ayah == null
                          ? ''
                          : '${surah.plainName} : ${AppDigits.of(ayah.number)}',
                      canNext: _uq < _total,
                      canPrevious: _uq > 1,
                      onNext: () => _go(_uq + 1),
                      onPrevious: () => _go(_uq - 1),
                      onLabel: _pick,
                      playing: hearing && audio.playing,
                      onListen: () {
                        final notifier = ref.read(mushafAudioProvider.notifier);
                        hearing
                            ? notifier.togglePause()
                            : notifier.playAyah(_uq);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
