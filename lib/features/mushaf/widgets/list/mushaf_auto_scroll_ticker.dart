import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_view_provider.dart';

/// Moves a [ScrollController] smoothly while auto-scroll runs.
///
/// Mix into the state of a scroll view; call [initAutoScroll] once with the
/// view's controller. The offset advances every frame by speed × elapsed
/// time, so the motion is even whatever the frame rate. Auto-scroll stops by
/// itself at the end.
mixin MushafAutoScrollTicker<T extends ConsumerStatefulWidget>
    on ConsumerState<T>, SingleTickerProviderStateMixin<T> {
  late final Ticker _ticker = createTicker(_tick);
  late ScrollController _scroll;
  Duration _last = Duration.zero;
  bool _listening = false;

  /// Attaches (or re-attaches) the controller to move.
  void initAutoScroll(ScrollController controller) {
    _scroll = controller;
    if (_listening) return;
    _listening = true;
    ref.listenManual<bool>(
      mushafAutoScrollProvider.select((s) => s.running),
      (_, running) => running ? _start() : _ticker.stop(),
      fireImmediately: true,
    );
  }

  void _start() {
    _last = Duration.zero;
    if (!_ticker.isActive) _ticker.start();
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (dt <= 0 || dt > 0.25 || !_scroll.hasClients) return;
    final position = _scroll.position;
    final speed = ref.read(mushafAutoScrollProvider).pixelsPerSecond;
    final next = position.pixels + speed * dt;
    if (next >= position.maxScrollExtent) {
      position.jumpTo(position.maxScrollExtent);
      ref.read(mushafAutoScrollProvider.notifier).stop();
      return;
    }
    position.jumpTo(next);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
