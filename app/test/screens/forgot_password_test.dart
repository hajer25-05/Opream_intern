import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/core/network/api_exception.dart';
import 'package:opream/core/theme/app_theme.dart';
import 'package:opream/features/auth/di/auth_di.dart';
import 'package:opream/features/auth/domain/repositories/auth_repository.dart';
import 'package:opream/features/auth/presentation/screens/forgot_password_screen.dart';

import '../helpers/render.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository([this.error]);
  final ApiException? error;
  final sent = <String>[];

  @override
  Future<void> forgotPassword(String email) async {
    sent.add(email);
    if (error != null) throw error!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Pumps the screen exactly like [renderScreen] (390x844 @1x, app theme,
/// fonts) but without writing a golden, so only the first test owns
/// `goldens/forgot_password.png`.
Future<void> _pumpScreen(WidgetTester tester, List<Override> overrides) async {
  await loadAppFonts();
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(ProviderScope(
    retry: (_, _) => null,
    overrides: overrides,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const ForgotPasswordScreen(),
    ),
  ));
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

Future<void> _submit(WidgetTester tester, String email) async {
  await tester.enterText(find.byType(TextField), email);
  await tester.tap(find.text('Send Reset Link'));
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

void main() {
  testWidgets('forgot_password matches design', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(tester, const ForgotPasswordScreen(),
        name: 'forgot_password', height: 844, overrides: overrides);
  });

  testWidgets('forgot_password validation error', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await _pumpScreen(tester, overrides);
    await tester.enterText(find.byType(TextField), 'sama@nub');
    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();
    expect(find.text('Please enter a valid email address.'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/forgot_password_error.png'));
  });

  testWidgets('forgot_password sent confirmation', (tester) async {
    final repo = _FakeAuthRepository();
    final overrides = await baseOverrides(user: fakeStudent());
    await _pumpScreen(tester, [...overrides, authRepositoryProvider.overrideWithValue(repo)]);
    await _submit(tester, 'sama@nub.edu.eg');
    expect(repo.sent, ['sama@nub.edu.eg']);
    expect(find.text('Check your email'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/forgot_password_sent.png'));
    // Dispose the screen so its resend-cooldown timer is cancelled.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('forgot_password treats an explicit account-not-found as sent', (tester) async {
    final repo = _FakeAuthRepository(ApiException('No account with that email', statusCode: 404, code: 'USER_NOT_FOUND'));
    final overrides = await baseOverrides(user: fakeStudent());
    await _pumpScreen(tester, [...overrides, authRepositoryProvider.overrideWithValue(repo)]);
    await _submit(tester, 'nobody@nub.edu.eg');
    expect(find.text('Check your email'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('forgot_password shows a bare 404 (missing route) as an error', (tester) async {
    final repo = _FakeAuthRepository(ApiException('Not found.', statusCode: 404));
    final overrides = await baseOverrides(user: fakeStudent());
    await _pumpScreen(tester, [...overrides, authRepositoryProvider.overrideWithValue(repo)]);
    await _submit(tester, 'sama@nub.edu.eg');
    expect(find.text('Check your email'), findsNothing);
    expect(find.text('Not found.'), findsOneWidget);
    expect(find.text('Send Reset Link'), findsOneWidget);
  });
}
