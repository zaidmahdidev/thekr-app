import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/app_digits.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_palette.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/audio/mushaf_ayah_picker.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_fonts_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_library_sheet.dart';
import 'package:thekr_app/features/mushaf/widgets/tafsir/mushaf_tafsir_verse_page.dart';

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
      title: 'انتقل إلى آية',
    );
    if (picked != null) _go(picked, animate: false);
  }

  void _close() => Navigator.of(context).pop(_uq);

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final ayah = MushafEngine.ayah(_uq);
    final surah = ayah == null ? null : MushafEngine.surah(ayah.surah);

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
            child: Column(
              children: [
                _TopBar(
                  palette: palette,
                  title: surah == null ? '' : 'سورة ${surah.plainName}',
                ),
                Expanded(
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
                        onOpenLibrary: () => showMushafTafsirLibrary(context),
                      );
                    },
                  ),
                ),
                _BottomBar(
                  palette: palette,
                  label: surah == null || ayah == null
                      ? ''
                      : '${surah.plainName} : ${AppDigits.of(ayah.number)}',
                  canNext: _uq < _total,
                  canPrevious: _uq > 1,
                  onNext: () => _go(_uq + 1),
                  onPrevious: () => _go(_uq - 1),
                  onLabel: _pick,
                  onFonts: () => showMushafTafsirFonts(context),
                  onLibrary: () => showMushafTafsirLibrary(context),
                  onClose: _close,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.palette, required this.title});

  final MushafPalette palette;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.brand,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 48.h,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                title,
                key: ValueKey(title),
                style: context.textStyles.titleSmall?.copyWith(
                  color: palette.onBrand,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.palette,
    required this.label,
    required this.canNext,
    required this.canPrevious,
    required this.onNext,
    required this.onPrevious,
    required this.onLabel,
    required this.onFonts,
    required this.onLibrary,
    required this.onClose,
  });

  final MushafPalette palette;
  final String label;
  final bool canNext;
  final bool canPrevious;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onLabel;
  final VoidCallback onFonts;
  final VoidCallback onLibrary;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    Widget button(AppIconData icon, String tip, VoidCallback? onTap) {
      return IconButton(
        tooltip: tip,
        onPressed: onTap == null
            ? null
            : () {
                onTap();
              },
        icon: AppIcon(
          icon,
          size: 22.sp,
          color: onTap == null
              ? palette.onBrand.withValues(alpha: 0.35)
              : palette.onBrand,
        ),
      );
    }

    return Material(
      color: palette.brand,
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(context.corners.xl),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
          child: Row(
            children: [
              button(HugeIcons.strokeRoundedTextFont, 'حجم الخط', onFonts),
              const Spacer(),
              // RTL: the previous verse is on the right, the next on the left.
              // The icons mirror in RTL, so "left" reads as pointing right.
              button(
                HugeIcons.strokeRoundedArrowLeft01,
                'الآية السابقة',
                canPrevious ? onPrevious : null,
              ),
              InkWell(
                borderRadius: BorderRadius.circular(context.corners.xl),
                onTap: onLabel,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.insets.md,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: palette.onBrand.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(context.corners.xl),
                  ),
                  child: Text(
                    label,
                    style: context.textStyles.labelLarge?.copyWith(
                      color: palette.onBrand,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              button(
                HugeIcons.strokeRoundedArrowRight01,
                'الآية التالية',
                canNext ? onNext : null,
              ),
              const Spacer(),
              button(
                HugeIcons.strokeRoundedLibrary,
                'مكتبة التفاسير',
                onLibrary,
              ),
              button(HugeIcons.strokeRoundedCancel01, 'إغلاق', onClose),
            ],
          ),
        ),
      ),
    );
  }
}
