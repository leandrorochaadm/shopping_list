import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/data/repositories/auth/auth_repository.dart';
import 'package:shopping_list/config/demo_link.dart';
import 'package:shopping_list/data/repositories/auth/auth_repository_local.dart';
import 'package:shopping_list/data/services/api_exception.dart';
import 'package:shopping_list/domain/models/demo_account.dart';
import 'package:shopping_list/ui/auth/widgets/login_screen.dart';
import 'package:shopping_list/ui/core/browser_address.dart';

import '../helpers/device_user.dart';
import '../helpers/viewport.dart';

class _SpyAuthRepository extends AuthRepositoryLocal {
  _SpyAuthRepository({super.latency = Duration.zero}) : super(signedIn: false);

  Object? failNextCall;
  int signInCalls = 0;
  String? lastEmail;
  String? lastPassword;

  @override
  Future<void> signIn({required String email, required String password}) async {
    signInCalls++;
    lastEmail = email;
    lastPassword = password;
    final failure = failNextCall;
    if (failure != null) {
      failNextCall = null;
      await Future<void>.delayed(latency);
      throw failure;
    }
    return super.signIn(email: email, password: password);
  }
}

class _SpyBrowserAddress extends BrowserAddress {
  Uri address = Uri.parse('https://shopping-list-ci3.pages.dev/?demo=1#/login');
  final replaced = <Uri>[];

  @override
  Uri get current => address;

  @override
  void replace(Uri address) {
    replaced.add(address);
    this.address = address;
  }
}

Future<void> _pump(
  WidgetTester tester,
  _SpyAuthRepository spy, {
  bool demoLink = false,
  Key? screenKey,
  _SpyBrowserAddress? browser,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWith((ref) => spy),
        deviceUserOverride(),
        demoAutoStartProvider.overrideWithValue(demoLink),
        browserAddressProvider.overrideWithValue(browser ?? _SpyBrowserAddress()),
      ],
      child: MaterialApp(home: LoginScreen(key: screenKey)),
    ),
  );
}

Finder get _email => find.byType(TextField).at(0);
Finder get _password => find.byType(TextField).at(1);

void main() {
  testWidgets('keeps both fields and the button above the keyboard', (
    tester,
  ) async {
    useIPhone12WithKeyboard(tester);
    await _pump(tester, _SpyAuthRepository());

    final button = find.widgetWithText(FilledButton, 'Entrar');
    expect(
      tester.getBottomLeft(_email).dy,
      lessThanOrEqualTo(iPhone12KeyboardFold),
    );
    expect(
      tester.getBottomLeft(_password).dy,
      lessThanOrEqualTo(iPhone12KeyboardFold),
    );
    expect(
      tester.getBottomLeft(button).dy,
      lessThanOrEqualTo(iPhone12KeyboardFold),
    );
    expect(
      tester.getTopLeft(_email).dy,
      lessThan(tester.getTopLeft(_password).dy),
    );
    expect(
      tester.getTopLeft(_password).dy,
      lessThan(tester.getTopLeft(button).dy),
    );
  });

  testWidgets('centers the form vertically with the keyboard down', (tester) async {
    useIPhone12(tester);
    await _pump(tester, _SpyAuthRepository());

    final bodyTop = tester.getBottomLeft(find.byType(AppBar)).dy;
    final formTop = tester.getTopLeft(_email).dy;
    final formBottom = tester.getBottomLeft(find.widgetWithText(OutlinedButton, 'Testar sem criar conta')).dy;
    expect((formTop + formBottom) / 2, moreOrLessEquals((bodyTop + iPhone12Size.height) / 2, epsilon: 1));
  });

  testWidgets('hides the password', (tester) async {
    useIPhone12(tester);
    await _pump(tester, _SpyAuthRepository());

    expect(tester.widget<TextField>(_password).obscureText, isTrue);
  });

  testWidgets('shows the empty-field sentence in a SnackBar', (tester) async {
    useIPhone12(tester);
    final spy = _SpyAuthRepository();
    await _pump(tester, spy);

    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pump();

    expect(find.text('Preencha o e-mail e a senha.'), findsOneWidget);
    expect(spy.signInCalls, 0);
  });

  testWidgets('shows the wrong-password sentence in a SnackBar', (
    tester,
  ) async {
    useIPhone12(tester);
    final spy = _SpyAuthRepository()..failNextCall = ApiException(401, 'invalid credentials');
    await _pump(tester, spy);

    await tester.enterText(_email, 'a@b.com');
    await tester.enterText(_password, 'wrong');
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('E-mail ou senha incorretos.'), findsOneWidget);
  });

  testWidgets('disables the form while signing in', (tester) async {
    useIPhone12(tester);
    final spy = _SpyAuthRepository(latency: const Duration(milliseconds: 50));
    await _pump(tester, spy);

    await tester.enterText(_email, 'a@b.com');
    await tester.enterText(_password, 'secret');
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pump();

    final button = find.widgetWithText(FilledButton, 'Entrando...');
    expect(button, findsOneWidget);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(tester.widget<TextField>(_email).enabled, isFalse);
    expect(tester.widget<TextField>(_password).enabled, isFalse);

    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets("submits from the password field's done key", (tester) async {
    useIPhone12(tester);
    final spy = _SpyAuthRepository();
    await _pump(tester, spy);

    await tester.enterText(_email, 'a@b.com');
    await tester.enterText(_password, 'secret');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(spy.signInCalls, 1);
  });

  testWidgets('shows nothing after a successful sign in', (tester) async {
    useIPhone12(tester);
    final spy = _SpyAuthRepository();
    await _pump(tester, spy);

    await tester.enterText(_email, 'a@b.com');
    await tester.enterText(_password, 'secret');
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
    expect(spy.isSignedIn, isTrue);
  });

  group('demo', () {
    Finder demoButton() => find.widgetWithText(OutlinedButton, 'Testar sem criar conta');

    testWidgets('offers the demo below the sign-in button', (tester) async {
      useIPhone12(tester);
      await _pump(tester, _SpyAuthRepository());

      expect(demoButton(), findsOneWidget);
      expect(
        tester.getTopLeft(demoButton()).dy,
        greaterThan(tester.getTopLeft(find.widgetWithText(FilledButton, 'Entrar')).dy),
      );
    });

    testWidgets('signs in with the demo account, without typing', (tester) async {
      useIPhone12(tester);
      final spy = _SpyAuthRepository();
      await _pump(tester, spy);

      await tester.tap(demoButton());
      await tester.pumpAndSettle();

      expect(spy.signInCalls, 1);
      expect(spy.lastEmail, DemoAccount.email);
      expect(spy.lastPassword, DemoAccount.password);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('locks both buttons while signing in', (tester) async {
      useIPhone12(tester);
      final spy = _SpyAuthRepository(latency: const Duration(milliseconds: 50));
      await _pump(tester, spy);

      await tester.tap(demoButton());
      await tester.pump();
      await tester.tap(demoButton(), warnIfMissed: false);
      await tester.pump();

      expect(tester.widget<OutlinedButton>(demoButton()).onPressed, isNull);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Entrando...')).onPressed, isNull);

      await tester.pump(const Duration(milliseconds: 100));
      expect(spy.signInCalls, 1);
    });

    testWidgets('shows the failure in a SnackBar', (tester) async {
      useIPhone12(tester);
      final spy = _SpyAuthRepository()..failNextCall = NetworkException(Exception('offline'));
      await _pump(tester, spy);

      await tester.tap(demoButton());
      await tester.pumpAndSettle();

      expect(find.text('Sem conexão. Tente de novo.'), findsOneWidget);
    });

    testWidgets('the demo link signs in on its own, without the form', (tester) async {
      useIPhone12(tester);
      final spy = _SpyAuthRepository(latency: const Duration(milliseconds: 50));
      await _pump(tester, spy, demoLink: true);

      expect(find.text('Abrindo a demonstração...'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(spy.signInCalls, 1);
      expect(spy.lastEmail, DemoAccount.email);
    });

    testWidgets('the demo link falls back to the form when it fails', (tester) async {
      useIPhone12(tester);
      final spy = _SpyAuthRepository()..failNextCall = NetworkException(Exception('offline'));
      await _pump(tester, spy, demoLink: true);
      await tester.pumpAndSettle();

      expect(find.text('Abrindo a demonstração...'), findsNothing);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text('Sem conexão. Tente de novo.'), findsOneWidget);
    });

    testWidgets('the demo link runs only once per opening', (tester) async {
      useIPhone12(tester);
      final spy = _SpyAuthRepository()..failNextCall = NetworkException(Exception('offline'));
      await _pump(tester, spy, demoLink: true);
      await tester.pumpAndSettle();

      // A new login screen in the same app, as after leaving the demo: no
      // second sign in.
      await _pump(tester, spy, demoLink: true, screenKey: const ValueKey('again'));
      await tester.pumpAndSettle();

      expect(spy.signInCalls, 1);
    });

    testWidgets('the demo link removes itself from the address, once', (tester) async {
      useIPhone12(tester);
      final browser = _SpyBrowserAddress();
      final spy = _SpyAuthRepository()..failNextCall = NetworkException(Exception('offline'));
      await _pump(tester, spy, demoLink: true, browser: browser);
      await tester.pumpAndSettle();
      await _pump(tester, spy, demoLink: true, browser: browser, screenKey: const ValueKey('again'));
      await tester.pumpAndSettle();

      expect(browser.replaced.map((uri) => uri.toString()), ['https://shopping-list-ci3.pages.dev/#/login']);
    });

    testWidgets('the demo button leaves the address alone', (tester) async {
      useIPhone12(tester);
      final browser = _SpyBrowserAddress();
      await _pump(tester, _SpyAuthRepository(), browser: browser);

      await tester.tap(demoButton());
      await tester.pumpAndSettle();

      expect(browser.replaced, isEmpty);
    });
  });
}
