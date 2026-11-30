import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opream/core/network/api_exception.dart';
import 'package:opream/features/auth/presentation/providers/auth_controller.dart';
import 'package:opream/core/router/routes.dart';
import 'package:opream/core/theme/app_theme.dart';
import 'package:opream/features/auth/presentation/screens/login_screen.dart';

import '../helpers/render.dart';

/// Signed-out controller whose login always fails like a 401 from the API.
class _FailingAuthController extends AuthController {
  @override
  AuthState build() => AuthState.signedOut;

  @override
  Future<void> login({required String email, required String password, required bool rememberMe}) async {
    throw ApiException('Invalid email or password.', statusCode: 401);
  }
}

/// Signed-out controller whose login waits on [completer]; counts calls.
class _PendingAuthController extends AuthController {
  final completer = Completer<void>();
  int calls = 0;

  @override
  AuthState build() => AuthState.signedOut;

  @override
  Future<void> login({required String email, required String password, required bool rememberMe}) {
    calls++;
    return completer.future;
  }
}

const _expired = 'Your session has expired. Please log in again.';

/// Signed out after a session expiry. Const on purpose: the screen must not
/// rely on AuthState identity to show the notice only once.
class _ExpiredAuthController extends AuthController {
  @override
  AuthState build() => const AuthState(status: AuthStatus.unauthenticated, message: _expired);
}

/// Pumps [LoginScreen] inside a GoRouter (no golden). Returns the container.
Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required List<Override> overrides,
  Size size = const Size(390, 844),
  EdgeInsets viewInsets = EdgeInsets.zero,
}) async {
  await loadAppFonts();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  Widget stub(String label) => Scaffold(body: Center(child: Text(label)));
  final router = GoRouter(
    initialLocation: Routes.login,
    routes: [
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.forgotPassword, builder: (_, _) => stub('forgot-password page')),
      GoRoute(path: Routes.activate, builder: (_, _) => stub('activate page')),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(ProviderScope(
    retry: (_, _) => null,
    overrides: overrides,
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(viewInsets: viewInsets),
        child: child!,
      ),
    ),
  ));
  await tester.pump();
  await tester.pump();
  return ProviderScope.containerOf(tester.element(find.byType(LoginScreen)));
}

Future<List<Override>> _signedOut(AuthController Function() create) async {
  final base = await baseOverrides(user: fakeStudent());
  // Keep the cache override; replace the signed-in fake.
  return [base.first, authControllerProvider.overrideWith(create)];
}

void main() {
  testWidgets('login matches design', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(tester, const LoginScreen(), name: 'login', height: 844, overrides: overrides);
  });

  testWidgets('login shows validation errors', (tester) async {
    await _pump(tester, overrides: await baseOverrides(user: fakeStudent()));
    await tester.enterText(find.byType(TextField).first, 'sama@nub');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email address.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/login_validation.png'));
  });

  testWidgets('login shows API error and remember me checked', (tester) async {
    await _pump(tester, overrides: await _signedOut(_FailingAuthController.new));
    await tester.enterText(find.byType(TextField).at(0), 'sama@nub.edu.eg');
    await tester.enterText(find.byType(TextField).at(1), 'wrong-pass');
    await tester.tap(find.text('Remember me'));
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Invalid email or password.'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/login_error.png'));
  });

  testWidgets('login shows a spinner and ignores taps while the request runs', (tester) async {
    final controller = _PendingAuthController();
    await _pump(tester, overrides: await _signedOut(() => controller));
    await tester.enterText(find.byType(TextField).at(0), 'sama@nub.edu.eg');
    await tester.enterText(find.byType(TextField).at(1), 'secret');
    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Login'), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField).at(0)).readOnly, isTrue);

    await tester.tap(find.byType(CircularProgressIndicator));
    await tester.pump();
    expect(controller.calls, 1);

    controller.completer.complete();
    await tester.pump();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Forgot password? opens the forgot-password screen', (tester) async {
    await _pump(tester, overrides: await _signedOut(() => _FailingAuthController()));
    // Tap inside the enlarged hit area, below the text itself.
    final text = tester.getRect(find.text('Forgot password?'));
    await tester.tapAt(Offset(text.center.dx, text.bottom + 15));
    await tester.pumpAndSettle();
    expect(find.text('forgot-password page'), findsOneWidget);
  });

  testWidgets('footer link opens the activation screen', (tester) async {
    await _pump(tester, overrides: await _signedOut(() => _FailingAuthController()));
    final footer = find.textContaining('Need account activation?', findRichText: true);
    // Tap just above the text, inside the padded hit area.
    final rect = tester.getRect(footer);
    await tester.tapAt(Offset(rect.center.dx, rect.top - 8));
    await tester.pumpAndSettle();
    expect(find.text('activate page'), findsOneWidget);
  });

  testWidgets('session-expired message is shown once and consumed', (tester) async {
    final container = await _pump(tester, overrides: await _signedOut(_ExpiredAuthController.new));
    await tester.pump();
    expect(find.text(_expired), findsOneWidget);
    expect(container.read(authControllerProvider).message, isNull);
    expect(container.read(authControllerProvider).status, AuthStatus.unauthenticated);

    // Let the snackbar go away, then rebuild the screen: no second notice.
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text(_expired), findsNothing);
    await tester.enterText(find.byType(TextField).first, 'x');
    await tester.pumpAndSettle();
    expect(find.text(_expired), findsNothing);
  });

  testWidgets('second test with the same const message still shows it', (tester) async {
    await _pump(tester, overrides: await _signedOut(_ExpiredAuthController.new));
    await tester.pump();
    expect(find.text(_expired), findsOneWidget);
  });

  testWidgets('landscape with the keyboard open scrolls instead of overflowing', (tester) async {
    await _pump(
      tester,
      overrides: await _signedOut(_FailingAuthController.new),
      size: const Size(568, 320),
      viewInsets: const EdgeInsets.only(bottom: 150),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Forgot password?').hitTestable(), findsOneWidget);
  });

  testWidgets('small portrait phone with the keyboard open does not overflow', (tester) async {
    await _pump(
      tester,
      overrides: await _signedOut(_FailingAuthController.new),
      size: const Size(320, 568),
      viewInsets: const EdgeInsets.only(bottom: 260),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('fields have accessible names', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, overrides: await _signedOut(_FailingAuthController.new));
    expect(
      tester.getSemantics(find.byType(TextField).at(0)),
      isSemantics(label: 'Academic Email', isTextField: true),
    );
    expect(
      tester.getSemantics(find.byType(TextField).at(1)),
      isSemantics(label: 'Password', isTextField: true, isObscured: true),
    );
    handle.dispose();
  });
}
