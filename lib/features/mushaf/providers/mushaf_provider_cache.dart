import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

extension MushafProviderCache on Ref {
  /// Keeps an auto-disposed provider's value for [duration] after its last
  /// listener leaves, so a verse scrolled away and back shows at once
  /// instead of loading again (and changing height while it does).
  void cacheFor(Duration duration) {
    final link = keepAlive();
    Timer? timer;
    onCancel(() => timer = Timer(duration, link.close));
    onResume(() => timer?.cancel());
    onDispose(() => timer?.cancel());
  }
}
