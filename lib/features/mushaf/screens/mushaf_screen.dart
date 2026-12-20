import 'package:auto_route/auto_route.dart';
import 'package:thekr_app/core/services/app_audio.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tasmee_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tasmee_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_tasmee_exit.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_view_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_auto_scroll_bar.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_surah_pill.dart';
import 'package:thekr_app/features/mushaf/widgets/list/mushaf_list_view.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_vertical_pages.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:thekr_app/features/mushaf/widgets/settings/mushaf_settings_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_audio_downloads.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_tafsir_engine.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tafsir_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_highlight_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_reader_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_audio_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_collections_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_audio_panel.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_mini_player.dart';
import 'package:thekr_app/features/mushaf/widgets/ayah_sheet/mushaf_ayah_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_bottom_bar.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_collection_chips.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_collections_drawer.dart';
import 'package:thekr_app/features/mushaf/widgets/collections/mushaf_note_editor.dart';
import 'package:thekr_app/features/mushaf/widgets/index/mushaf_index_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/search/mushaf_search_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_top_bar.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_welcome_sheet.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_banner_art.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_page.dart';
import 'package:thekr_app/features/mushaf/widgets/page/mushaf_spread.dart';
import 'package:thekr_app/features/mushaf/screens/mushaf_tafsir_screen.dart';
import 'dart:async';
import 'package:thekr_app/core/widgets/toast_utils.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_khatma_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/khatma/mushaf_khatma_done_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/khatma/mushaf_khatma_progress_line.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_zoom_provider.dart';

/// The new Quran reader («قرآن»): Mushaf pages full screen, bars on a tap.
@RoutePage()
class MushafScreen extends ConsumerStatefulWidget {
  const MushafScreen({super.key, this.page});

  /// Page to open on; the last read page when null.
  final int? page;

  @override
  ConsumerState<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends ConsumerState<MushafScreen> {
  late PageController _controller;

  /// Kept from initState: dispose cannot use `ref`.
  late final MushafKhatmaNotifier _khatmas;
  StreamSubscription<MushafKhatmaEvent>? _khatmaEvents;

  /// The pages on screen, for the khatmas' reading count.
  void _visit(int page) => _khatmas.visit([
    page,
    if (_spread && page < MushafEngine.pageCount) page + 1,
  ]);

  void _onKhatmaEvent(MushafKhatmaEvent event) {
    if (!mounted) return;
    switch (event) {
      case MushafWirdDone():
        showToast(text: 'أتممت ورد اليوم من «${event.khatma.name}»');
      case MushafKhatmaFinished():
        showKhatmaDone(context, event.khatma, next: event.next);
    }
  }

  @override
  void initState() {
    super.initState();
    _khatmas = ref.read(mushafKhatmaProvider.notifier);
    _khatmaEvents = _khatmas.events.listen(_onKhatmaEvent);
    final asked = widget.page;
    final page = asked != null && asked >= 1 && asked <= MushafEngine.pageCount
        ? asked
        : ref.read(mushafReaderProvider).page;
    _controller = PageController(initialPage: page - 1);
    // The reader state follows after this frame: providers cannot change
    // while the tree is building.
    if (page != ref.read(mushafReaderProvider).page) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted)
          ref.read(mushafReaderProvider.notifier).onPageChanged(page);
      });
    }
    MushafEngine.prefetch(page);
    // The banner frame in every theme, so switching themes never blinks.
    for (final theme in MushafTheme.values) {
      MushafBannerArt.preload(MushafPalette.of(theme));
    }
    // Bars and selection live in app-wide providers: start every visit
    // clean, so the first tap on the page shows the bars as expected.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(mushafReaderProvider.notifier).setChrome(false);
      ref.read(mushafHighlightProvider.notifier).clearSelection();
      // No page is enlarged on a fresh visit (page turning on).
      ref.read(mushafZoomedProvider.notifier).state = false;
      _khatmas.rollDay();
      _visit(ref.read(mushafReaderProvider).page);
      // First visit after the update: what is new, where bookmarks went.
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) showMushafWelcomeOnce(context);
      });
    });
    // Saved recitations are found by path, so the folder is resolved early.
    MushafAudioDownloads.init();
    MushafTafsirEngine.init().then((_) {
      if (mounted) {
        ref.read(mushafTafsirSourcesProvider.notifier).state =
            MushafTafsirEngine.sources();
      }
    });
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    _setAwake(ref.read(mushafSettingsProvider).keepAwake);
  }

  void _setAwake(bool on) {
    (on ? WakelockPlus.enable() : WakelockPlus.disable()).catchError((_) {});
  }

  @override
  void dispose() {
    _khatmas.leave();
    _khatmaEvents?.cancel();
    // Leaving the reader ends a test and releases the microphone.
    if (MushafTasmeeEngine.isActive) MushafTasmeeEngine.exit();
    _controller.dispose();
    _setAwake(false);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  /// Two facing pages on wide screens (a tablet held sideways), as in an
  /// open Mushaf; one page elsewhere.
  bool _spread = false;

  static bool _isWide(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width > size.height && size.width >= 900;
  }

  /// Item of the page view showing [page]: spreads hold pages 1-2, 3-4…
  int _indexOf(int page) => _spread ? (page - 1) ~/ 2 : page - 1;

  void _onPageChanged(int index) {
    final page = _spread ? index * 2 + 1 : index + 1;
    ref.read(mushafReaderProvider.notifier).onPageChanged(page);
    ref.read(mushafHighlightProvider.notifier).clearSelection();
    ref.read(mushafTasmeeProvider.notifier).setPage(page);
    MushafEngine.prefetch(page);
    _readyHiddenFonts(page);
  }

  /// Tasmee: the hidden fonts of the pages either side, so turning to them
  /// shows their words hidden at once.
  void _readyHiddenFonts(int page) {
    if (!ref.read(mushafTasmeeProvider).active) return;
    for (final p in [page, page + 1, page - 1]) {
      if (p >= 1 && p <= MushafEngine.pageCount) {
        ref.read(mushafHiddenFontProvider(p).future).ignore();
      }
    }
  }

  void _onJump(MushafJumpRequest? previous, MushafJumpRequest? request) {
    if (request == null) return;
    final uq = request.ayahUq;
    if (uq != null) {
      ref.read(mushafHighlightProvider.notifier).pulse(uq);
      ref.read(mushafReaderProvider.notifier).rememberAyah(uq);
    }
    // List mode and auto-scroll follow the request in their own views.
    if (!_controller.hasClients) return;
    final target = _indexOf(request.page);
    final current = _controller.page?.round() ?? target;
    if (request.animate || (target - current).abs() == 1) {
      _controller.animateToPage(
        target,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      _controller.jumpToPage(target);
    }
  }

  /// After list mode or auto-scroll, the page view comes back: show the page
  /// the reader reached there.
  void _resyncPages() {
    // The page view is rebuilt from scratch: give it a controller that starts
    // on the page reached, so it opens there directly (no jump, no flash).
    final old = _controller;
    _controller = PageController(
      initialPage: _indexOf(ref.read(mushafReaderProvider).page),
    );
    // Disposed once the outgoing view has finished fading out.
    Future.delayed(const Duration(milliseconds: 600), old.dispose);
  }

  /// A verse opened from list mode: highlight it and open its sheet.
  Future<void> _openAyah(int uq) async {
    ref.read(mushafHighlightProvider.notifier).select(uq);
    ref.read(mushafReaderProvider.notifier).rememberAyah(uq);
    await showMushafAyahSheet(context, ayahUqs: [uq], hooks: _sheetHooks);
    if (mounted) ref.read(mushafHighlightProvider.notifier).clearSelection();
  }

  void _toggleDisplayMode() {
    ref.read(mushafDisplayModeProvider.notifier).toggle();
  }

  /// Recitation testing on the page on screen. It needs the Mushaf pages
  /// and the microphone, so list mode, auto-scroll and any playback (the
  /// recitation, the radio) stop first.
  Future<void> _toggleTasmee() async {
    final tasmee = ref.read(mushafTasmeeProvider.notifier);
    if (ref.read(mushafTasmeeProvider).active) {
      tasmee.stop();
      return;
    }
    ref.read(mushafDisplayModeProvider.notifier).set(MushafDisplayMode.page);
    ref.read(mushafAutoScrollProvider.notifier).stop();
    // Silence for the microphone: the recitation and the radio stop.
    await AppAudio.claim('tasmee');
    // Its controls in view; a tap on the page hides and shows them.
    ref.read(mushafReaderProvider.notifier).setChrome(true);
    await tasmee.start(ref.read(mushafReaderProvider).page);
    _readyHiddenFonts(ref.read(mushafReaderProvider).page);
  }

  void _startAutoScroll() {
    ref.read(mushafReaderProvider.notifier).setChrome(false);
    ref.read(mushafAutoScrollProvider.notifier).start();
  }

  Future<void> _onSelectionDone() async {
    final selected = ref.read(mushafHighlightProvider).selected;
    if (selected.isEmpty) return;
    ref.read(mushafReaderProvider.notifier).rememberAyah(selected.first);
    await showMushafAyahSheet(
      context,
      ayahUqs: List.of(selected),
      hooks: _sheetHooks,
    );
    if (mounted) ref.read(mushafHighlightProvider.notifier).clearSelection();
  }

  /// Opens the recitation panel from the first verse of the page on screen.
  void _openAudio() {
    final page = ref.read(mushafReaderProvider).page;
    final first = MushafEngine.firstAyahOfPage(page);
    if (first == null) return;
    showMushafAudioPanel(context, startUq: first.uq);
  }

  MushafAyahSheetHooks get _sheetHooks => MushafAyahSheetHooks(
    collections: (uqs) => MushafCollectionChips(ayahUqs: uqs),
    onNote: (context, uq) => showMushafNoteEditor(context, uq),
    onTafsir: (sheetContext, uq) {
      Navigator.of(sheetContext).pop();
      _openTafsir(uq);
    },
  );

  /// Opens the tafsir on [uq]; on return the Mushaf shows the verse the user
  /// stopped at and pulses it.
  Future<void> _openTafsir(int uq) async {
    final last = await openMushafTafsir(context, uq);
    if (!mounted || last == null) return;
    mushafGoToAyah(ref, last);
  }

  /// From the top bar: the verse last worked with if it is on this page,
  /// otherwise the first verse of the page.
  void _openTafsirForPage() {
    final page = ref.read(mushafReaderProvider).page;
    final last = MushafReaderNotifier.lastAyah;
    final lastAyah = last == null ? null : MushafEngine.ayah(last);
    final uq = lastAyah != null && lastAyah.page == page
        ? lastAyah.uq
        : MushafEngine.firstAyahOfPage(page)?.uq;
    if (uq != null) _openTafsir(uq);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<MushafJumpRequest?>(mushafJumpProvider, _onJump);
    ref.listen<bool>(
      mushafSettingsProvider.select((s) => s.keepAwake),
      (_, on) => _setAwake(on),
    );
    final wide = _isWide(context);
    if (wide != _spread) {
      _spread = wide;
      // Same page, other layout: a controller that starts on its item.
      _resyncPages();
    }
    final palette = ref.watch(mushafPaletteProvider);
    final chrome = ref.watch(
      mushafReaderProvider.select((s) => s.chromeVisible),
    );
    final reciting = ref.watch(mushafAudioProvider.select((s) => s.active));
    final testing = ref.watch(mushafTasmeeProvider.select((t) => t.active));
    // Tasmee controls: shown and hidden with a tap like the bars, and shown
    // by themselves while a word waits to be corrected.
    final correcting = ref.watch(
      mushafTasmeeSessionProvider.select((t) => t.status.correction != null),
    );
    final tasmeeShown = testing && (chrome || correcting);
    final mode = ref.watch(mushafDisplayModeProvider);
    final autoScrolling = ref.watch(
      mushafAutoScrollProvider.select((s) => s.active),
    );
    // Starting a recitation brings the bars, with the player above them,
    // so its controls are at hand; a tap on the page hides them all.
    ref.listen<bool>(mushafAudioProvider.select((s) => s.active), (was, now) {
      if (now && was != true) {
        ref.read(mushafReaderProvider.notifier).setChrome(true);
      }
    });
    // Whatever moved the page (swipe, list, jump), the khatmas count it.
    ref.listen<int>(
      mushafReaderProvider.select((s) => s.page),
      (_, page) => _visit(page),
    );
    final zoomed = ref.watch(mushafZoomedProvider);
    final vertical =
        ref.watch(mushafSettingsProvider.select((s) => s.pageFlow)) ==
        MushafPageFlow.vertical;
    ref.listen<MushafDisplayMode>(mushafDisplayModeProvider, (_, m) {
      if (m == MushafDisplayMode.page) _resyncPages();
    });
    ref.listen<bool>(mushafAutoScrollProvider.select((s) => s.active), (_, on) {
      if (!on) _resyncPages();
    });
    // Keeps the category tints on the pages in step with the collections.
    ref.watch(mushafMarksSyncProvider);

    final overlay = palette.isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: palette.page,
      ),
      child: Scaffold(
        backgroundColor: palette.page,
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: Stack(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: mode == MushafDisplayMode.list
                    ? MushafListView(
                        key: const ValueKey('list'),
                        onTap: () => ref
                            .read(mushafReaderProvider.notifier)
                            .toggleChrome(),
                        onOpenAyah: _openAyah,
                      )
                    : autoScrolling || vertical
                    ? MushafVerticalPages(
                        key: const ValueKey('vertical'),
                        onSelectionDone: _onSelectionDone,
                      )
                    : PageView.builder(
                        key: ValueKey(_spread ? 'spreads' : 'pages'),
                        // An enlarged page moves under one finger instead of turning.
                        physics: zoomed
                            ? const NeverScrollableScrollPhysics()
                            : null,
                        controller: _controller,
                        itemCount: _spread
                            ? (MushafEngine.pageCount + 1) ~/ 2
                            : MushafEngine.pageCount,
                        onPageChanged: _onPageChanged,
                        itemBuilder: (context, index) => _spread
                            ? MushafSpread(
                                key: ValueKey('s$index'),
                                rightPage: index * 2 + 1,
                                onSelectionDone: _onSelectionDone,
                              )
                            : MushafPage(
                                key: ValueKey(index),
                                page: index + 1,
                                onSelectionDone: _onSelectionDone,
                              ),
                      ),
              ),
              if (mode == MushafDisplayMode.list && !chrome)
                MushafSurahPill(palette: palette),
              // Tasmee: the exit label comes and goes with the controls.
              if (testing)
                _Chrome(
                  visible: tasmeeShown,
                  alignment: Alignment.topCenter,
                  hiddenOffset: const Offset(0, -1.5),
                  child: MushafTasmeeExit(
                    palette: palette,
                    onExit: _toggleTasmee,
                  ),
                ),
              // Today's khatma portion, as a hair-thin line at the top.
              Positioned(
                top: MediaQuery.paddingOf(context).top,
                left: 0,
                right: 0,
                child: MushafKhatmaProgressLine(palette: palette),
              ),
              _Chrome(
                visible: chrome && !testing,
                alignment: Alignment.topCenter,
                hiddenOffset: const Offset(0, -1),
                child: MushafTopBar(
                  palette: palette,
                  onBack: () => context.maybePop(),
                  onIndex: () => showMushafIndex(context),
                  onSearch: () => showMushafSearch(context),
                  onBookmarks: () => showMushafCollections(context),
                ),
              ),
              // The player and the bottom bar share one column: when the bar
              // slides in, the player rides up on top of it instead of being
              // hidden, and the page keeps room for the player (see
              // MushafPage), so no verse is ever covered.
              Align(
                alignment: Alignment.bottomCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: reciting && chrome
                          ? MushafMiniPlayer(
                              palette: palette,
                              withSafeArea: !chrome && !autoScrolling,
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                    if (autoScrolling) MushafAutoScrollBar(palette: palette),
                    // Kept built while hidden: it opens the result when a
                    // test finishes.
                    if (testing)
                      IgnorePointer(
                        ignoring: !tasmeeShown,
                        child: AnimatedSlide(
                          offset: tasmeeShown
                              ? Offset.zero
                              : const Offset(0, 1.2),
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: AnimatedOpacity(
                            opacity: tasmeeShown ? 1 : 0,
                            duration: const Duration(milliseconds: 180),
                            child: MushafTasmeeControls(isDark: palette.isDark),
                          ),
                        ),
                      ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: chrome && !autoScrolling && !testing
                          ? MushafBottomBar(
                              onTasmee: _toggleTasmee,
                              listMode: mode == MushafDisplayMode.list,
                              palette: palette,
                              onPlay: _openAudio,
                              onTafsir: _openTafsirForPage,
                              onDisplayMode: _toggleDisplayMode,
                              onAutoScroll: _startAutoScroll,
                              onSettings: () => showMushafSettings(context),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Slides and fades a bar in and out from its edge.
class _Chrome extends StatelessWidget {
  const _Chrome({
    required this.visible,
    required this.alignment,
    required this.hiddenOffset,
    required this.child,
  });

  final bool visible;
  final Alignment alignment;
  final Offset hiddenOffset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedSlide(
          offset: visible ? Offset.zero : hiddenOffset,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: const Duration(milliseconds: 180),
            child: child,
          ),
        ),
      ),
    );
  }
}
