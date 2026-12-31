import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_settings_provider.dart';
import 'package:thekr_app/features/mushaf/providers/mushaf_tasmee_provider.dart';
import 'package:thekr_app/features/mushaf/widgets/tasmee/mushaf_tasmee_action_button.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

/// The server engine: its address (saved as typed) and a connection check.
class MushafTasmeeServerField extends ConsumerStatefulWidget {
  const MushafTasmeeServerField({super.key});

  @override
  ConsumerState<MushafTasmeeServerField> createState() =>
      _MushafTasmeeServerFieldState();
}

class _MushafTasmeeServerFieldState
    extends ConsumerState<MushafTasmeeServerField> {
  late final TextEditingController _controller = TextEditingController(
    text: ref.read(mushafTasmeeSessionProvider).status.serverUrl,
  );
  bool _checking = false;

  /// Result of the last check (null before any).
  bool? _reachable;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _checking = true;
      _reachable = null;
    });
    final ok = await ref
        .read(mushafTasmeeSessionProvider.notifier)
        .testServer();
    if (!mounted) return;
    setState(() {
      _checking = false;
      _reachable = ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(mushafPaletteProvider);
    final notifier = ref.read(mushafTasmeeSessionProvider.notifier);
    final radius = BorderRadius.circular(context.corners.lg);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color, width: 1.2),
    );

    final reachable = _reachable;
    return Container(
      padding: EdgeInsets.all(context.insets.md),
      decoration: BoxDecoration(color: palette.card, borderRadius: radius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.qInThisModeWordsDo,
            style: context.textStyles.labelMedium?.copyWith(
              color: palette.inkMuted,
            ),
          ),
          SizedBox(height: context.insets.sm),
          TextField(
            controller: _controller,
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.url,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            cursorColor: palette.brand,
            style: context.textStyles.bodyMedium?.copyWith(color: palette.ink),
            onChanged: (v) {
              notifier.setServerUrl(v);
              if (_reachable != null) setState(() => _reachable = null);
            },
            onSubmitted: (_) => _check(),
            scrollPadding: EdgeInsets.only(bottom: 120.h),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: palette.surface,
              labelText: context.l10n.qServerAddress,
              labelStyle: TextStyle(color: palette.inkMuted),
              floatingLabelStyle: TextStyle(color: palette.brand),
              hintText: 'https://example.com',
              hintTextDirection: TextDirection.ltr,
              hintStyle: TextStyle(color: palette.inkMuted),
              prefixIcon: Padding(
                padding: EdgeInsets.all(10.w),
                child: AppIcon(
                  HugeIcons.strokeRoundedLink01,
                  size: 18.sp,
                  color: palette.inkMuted,
                ),
              ),
              border: border(palette.ink.withValues(alpha: 0.12)),
              enabledBorder: border(palette.ink.withValues(alpha: 0.12)),
              focusedBorder: border(palette.brand),
            ),
          ),
          SizedBox(height: context.insets.sm),
          Row(
            children: [
              MushafTasmeeActionButton(
                palette: palette,
                label: context.l10n.qTestConnection,
                icon: HugeIcons.strokeRoundedWifi01,
                busy: _checking,
                onTap: _checking ? null : _check,
              ),
              SizedBox(width: context.insets.sm),
              if (reachable != null)
                Expanded(
                  child: Text(
                    reachable
                        ? context.l10n.qConnectedToTheServer
                        : context.l10n.qCouldNotConnectCheckThe,
                    style: context.textStyles.labelMedium?.copyWith(
                      color: (reachable ? palette.correct : palette.mistake)
                          .withValues(alpha: 1),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
