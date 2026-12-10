import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';

/// Where the reader is and what it shows.
class MushafReaderState {
  /// Page on screen, 1..604.
  final int page;

  /// Whether the bars are shown (a tap on the page toggles them).
  final bool chromeVisible;

  const MushafReaderState({required this.page, this.chromeVisible = false});

  MushafReaderState copyWith({int? page, bool? chromeVisible}) =>
      MushafReaderState(
        page: page ?? this.page,
        chromeVisible: chromeVisible ?? this.chromeVisible,
      );
}

class MushafReaderNotifier extends StateNotifier<MushafReaderState> {
  MushafReaderNotifier() : super(MushafReaderState(page: _readLastPage()));

  /// The previous reader's key, kept so the last page carries over and an
  /// older app version on another device still understands it.
  static const _lastPageKey = 'pageNumber';
  static const _lastAyahKey = 'mushaf.lastAyah';

  static int _readLastPage() {
    final page = CacheHelper.getData(key: _lastPageKey);
    return page is int && page >= 1 && page <= MushafEngine.pageCount
        ? page
        : 1;
  }

  /// Unique number of the verse the user last interacted with, or null.
  static int? get lastAyah {
    final uq = CacheHelper.getData(key: _lastAyahKey);
    return uq is int && uq > 0 ? uq : null;
  }

  /// Called by the page view; remembers the page as the last read one.
  void onPageChanged(int page) {
    if (page == state.page) return;
    state = state.copyWith(page: page);
    CacheHelper.saveData(key: _lastPageKey, value: page);
  }

  /// Remembers the verse the user worked with, so the reader can come back
  /// to the exact verse, not only the page.
  void rememberAyah(int uq) {
    CacheHelper.saveData(key: _lastAyahKey, value: uq);
  }

  void toggleChrome() =>
      state = state.copyWith(chromeVisible: !state.chromeVisible);

  void setChrome(bool visible) {
    if (visible != state.chromeVisible) {
      state = state.copyWith(chromeVisible: visible);
    }
  }
}

final mushafReaderProvider =
    StateNotifierProvider<MushafReaderNotifier, MushafReaderState>(
      (ref) => MushafReaderNotifier(),
    );

/// Asks the page view to show a page (and optionally pulse a verse on it).
/// The screen listens and animates/jumps the controller.
class MushafJumpRequest {
  final int page;

  /// Verse to pulse once the page is shown.
  final int? ayahUq;

  /// Animate instead of jumping (used for neighbouring pages).
  final bool animate;
  final int _id;

  MushafJumpRequest(this.page, {this.ayahUq, this.animate = false})
    : _id = DateTime.now().microsecondsSinceEpoch;

  @override
  bool operator ==(Object other) =>
      other is MushafJumpRequest && other._id == _id;

  @override
  int get hashCode => _id.hashCode;
}

final mushafJumpProvider = StateProvider<MushafJumpRequest?>((ref) => null);

/// Jumps the reader to a verse: shows its page and pulses it.
void mushafGoToAyah(WidgetRef ref, int uq) {
  final ayah = MushafEngine.ayah(uq);
  if (ayah == null) return;
  ref.read(mushafJumpProvider.notifier).state = MushafJumpRequest(
    ayah.page,
    ayahUq: uq,
  );
}

void mushafGoToPage(WidgetRef ref, int page, {bool animate = false}) {
  ref.read(mushafJumpProvider.notifier).state = MushafJumpRequest(
    page.clamp(1, MushafEngine.pageCount),
    animate: animate,
  );
}
