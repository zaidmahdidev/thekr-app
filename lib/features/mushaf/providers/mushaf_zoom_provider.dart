import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/services/cache_helper.dart';

/// Two fingers are on a page, pinching: the reader does not turn pages
/// meanwhile.
final mushafZoomedProvider = StateProvider<bool>((ref) => false);

/// Text size of the Mushaf pages, pinched with two fingers (1 = the page
/// fitted to the screen). Above 1 the words flow onto more lines and the
/// page scrolls down. The same for every page; kept between visits.
class MushafTextScaleNotifier extends StateNotifier<double> {
  MushafTextScaleNotifier() : super(_read());

  static const _key = 'mushaf.textScale';
  static const min = 1.0;
  static const max = 2.4;

  static double _read() {
    final v = CacheHelper.getData(key: _key);
    return v is num ? v.toDouble().clamp(min, max) : min;
  }

  /// While pinching: follows the fingers.
  void live(double value) => state = value.clamp(min, max);

  /// Back to the page's own size.
  void reset() {
    state = min;
    CacheHelper.saveData(key: _key, value: state);
  }

  /// The fingers lifted: near the page's own size snaps back to it; saved.
  void settle() {
    if (state < 1.08) state = min;
    CacheHelper.saveData(key: _key, value: state);
  }
}

final mushafTextScaleProvider =
    StateNotifierProvider<MushafTextScaleNotifier, double>(
      (ref) => MushafTextScaleNotifier(),
    );
