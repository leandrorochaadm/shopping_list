import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/data/repositories/auth/auth_repository.dart';
import 'package:shopping_list/data/repositories/auth/auth_repository_local.dart';
import 'package:shopping_list/data/services/api_exception.dart';
import 'package:shopping_list/domain/models/demo_account.dart';
import 'package:shopping_list/ui/auth/view_model/demo_session_view_model.dart';
import 'package:shopping_list/ui/auth/widgets/demo_banner.dart';

import '../helpers/viewport.dart';

const _bannerText = 'Demonstração: conta de teste, os dados voltam ao original todo dia.';

class _SpyAuthRepository extends AuthRepositoryLocal {
  _SpyAuthRepository({super.email}) : super(latency: Duration.zero);

  Object? failNextCall;
  int signOutCalls = 0;

  @override
  Future<void> signOut() async {
    signOutCalls++;
    final failure = failNextCall;
    failNextCall = null;
    if (failure != null) throw failure;
    return super.signOut();
  }
}

Future<void> _pump(WidgetTester tester, AuthRepository auth, {EdgeInsets notch = EdgeInsets.zero}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWith((ref) => auth)],
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(padding: notch, viewPadding: notch),
          child: DemoBannerFrame(child: child),
        ),
        home: Scaffold(
          appBar: AppBar(title: const Text('Lista de compras')),
          body: const Text('conteúdo'),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  group('DemoSessionViewModel', () {
    test('follows the session: on with the demo, off with anyone else', () async {
      final auth = AuthRepositoryLocal(signedIn: false, latency: Duration.zero);
      addTearDown(auth.dispose);
      final container = ProviderContainer.test(overrides: [authRepositoryProvider.overrideWith((ref) => auth)]);
      final sub = container.listen(demoSessionProvider, (_, _) {});
      expect(sub.read(), isFalse);

      await auth.signIn(email: DemoAccount.email, password: DemoAccount.password);
      await pumpEventQueue();
      expect(sub.read(), isTrue);

      await auth.signOut();
      await pumpEventQueue();
      expect(sub.read(), isFalse);

      await auth.signIn(email: 'leandro@example.com', password: 'x');
      await pumpEventQueue();
      expect(sub.read(), isFalse);
    });
  });

  testWidgets('shows the banner on top while the demo is signed in', (tester) async {
    useIPhone12(tester);
    await _pump(tester, _SpyAuthRepository(email: DemoAccount.email));

    expect(find.text(_bannerText), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Entrar na minha conta'), findsOneWidget);
    // Above the screen, never over it.
    final bannerBottom = tester.getBottomLeft(find.byType(DemoBanner)).dy;
    expect(tester.getTopLeft(find.byType(AppBar)).dy, greaterThanOrEqualTo(bannerBottom));
  });

  testWidgets('shows no banner for a real account', (tester) async {
    useIPhone12(tester);
    await _pump(tester, _SpyAuthRepository(email: 'leandro@example.com'));

    expect(find.text(_bannerText), findsNothing);
    expect(tester.getTopLeft(find.byType(AppBar)).dy, 0);
  });

  testWidgets('takes the notch for itself, so the screen does not pad twice', (tester) async {
    useIPhone12(tester);
    const notch = EdgeInsets.only(top: 47);
    await _pump(tester, _SpyAuthRepository(email: DemoAccount.email), notch: notch);

    final bannerTop = tester.getTopLeft(find.byIcon(Icons.info_outline)).dy;
    expect(bannerTop, greaterThanOrEqualTo(notch.top));
    final screenPadding = MediaQuery.paddingOf(tester.element(find.byType(AppBar)));
    expect(screenPadding.top, 0);
  });

  testWidgets('"Entrar na minha conta" signs out and the banner goes away', (tester) async {
    useIPhone12(tester);
    final auth = _SpyAuthRepository(email: DemoAccount.email);
    await _pump(tester, auth);

    await tester.tap(find.widgetWithText(TextButton, 'Entrar na minha conta'));
    await tester.pumpAndSettle();

    expect(auth.signOutCalls, 1);
    expect(auth.isSignedIn, isFalse);
    expect(find.text(_bannerText), findsNothing);
  });

  testWidgets('shows a failed sign out in a SnackBar', (tester) async {
    useIPhone12(tester);
    final auth = _SpyAuthRepository(email: DemoAccount.email)..failNextCall = NetworkException(Exception('offline'));
    await _pump(tester, auth);

    await tester.tap(find.widgetWithText(TextButton, 'Entrar na minha conta'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text(_bannerText), findsOneWidget);
  });
}
