import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping_list/preview/preview_overrides.dart';
import 'package:shopping_list/ui/core/app_locale.dart';
import 'package:shopping_list/ui/core/themes/app_theme.dart';

/// Phone-sized screen (390x844 logical pixels).
void usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Turns the system "reduce motion" on for one test.
void useReduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// Pumps [screen] with the app theme, on a phone, with the given theme, font scale and platform.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  List<Override>? overrides,
  Brightness brightness = Brightness.light,
  double textScale = 1,
  TargetPlatform platform = TargetPlatform.android,
}) async {
  usePhone(tester);
  final base = brightness == Brightness.dark ? AppTheme.dark : AppTheme.light;
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides ?? previewOverrides,
      child: MaterialApp.router(
        routerConfig: GoRouter(
          routes: [GoRoute(path: '/', builder: (_, _) => screen)],
        ),
        theme: base.copyWith(platform: platform),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appSupportedLocales,
        locale: ptBrLocale,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
}

/// Scrolls the main vertical list to the end, so lazily built items are laid out too.
Future<void> scrollToEnd(WidgetTester tester) async {
  final vertical = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
  if (vertical.evaluate().isEmpty) return;
  await tester.drag(vertical.first, const Offset(0, -3000));
  await tester.pumpAndSettle();
}

/// Lets the fake repositories (400 ms latency, started in cascade) finish before the test ends.
Future<void> settleScreen(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  await tester.pumpAndSettle();
}
