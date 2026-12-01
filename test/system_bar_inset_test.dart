import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thekr_app/core/theme/app_theme.dart';
import 'package:thekr_app/core/widgets/app_scaffold.dart';
import 'package:thekr_app/features/settings/providers/settings_provider.dart';

/// The phone with the three buttons: the app is drawn behind a 48 px bar.
void _threeButtons(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  const bar = FakeViewPadding(bottom: 48);
  tester.view.padding = bar;
  tester.view.viewPadding = bar;
  addTearDown(tester.view.reset);
}

Widget _app(Widget home) => ProviderScope(
  child: ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, __) => MaterialApp(
      theme: AppTheme.light(AppThemeType.defaultTheme),
      home: home,
    ),
  ),
);

void main() {
  testWidgets('the end of a screen stays above the system bar', (tester) async {
    _threeButtons(tester);
    await tester.pumpWidget(
      _app(
        AppScaffold(
          body: ListView(
            // an explicit padding: this is what hid the last item before
            padding: const EdgeInsets.all(16),
            children: [
              for (var i = 0; i < 30; i++)
                SizedBox(key: ValueKey('item$i'), height: 80, child: Text('$i')),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pumpAndSettle();

    final last = tester.getBottomLeft(find.byKey(const ValueKey('item29'))).dy;
    // 780 high, the bar takes the last 48: the item must end above 732.
    expect(last, lessThanOrEqualTo(780 - 48));
  });

  testWidgets('a screen with a button at the bottom keeps it clear', (
    tester,
  ) async {
    _threeButtons(tester);
    await tester.pumpWidget(
      _app(
        AppScaffold(
          body: Column(
            children: [
              const Expanded(child: SizedBox()),
              SizedBox(
                key: const ValueKey('button'),
                height: 50,
                child: const Text('تم'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester.getBottomLeft(find.byKey(const ValueKey('button'))).dy,
      lessThanOrEqualTo(780 - 48),
    );
  });

  testWidgets('without a system bar nothing moves', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        AppScaffold(
          body: Column(
            children: [
              const Expanded(child: SizedBox()),
              SizedBox(
                key: const ValueKey('button'),
                height: 50,
                child: const Text('تم'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getBottomLeft(find.byKey(const ValueKey('button'))).dy, 780);
  });
}
