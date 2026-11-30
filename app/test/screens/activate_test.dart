import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/core/theme/app_theme.dart';
import 'package:opream/features/auth/di/auth_di.dart';
import 'package:opream/features/auth/domain/repositories/auth_repository.dart';
import 'package:opream/features/auth/presentation/screens/activate_screen.dart';

import '../helpers/render.dart';

String _jwt(Map<String, Object?> payload) {
  String seg(Object o) => base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${seg({'alg': 'HS256', 'typ': 'JWT'})}.${seg(payload)}.c2lnbmF0dXJl';
}

const _email = 'std-2024-91048@nahda.edu';
final _future = DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000;

/// Records activate calls; the call never completes so no navigation happens.
class _FakeAuthRepo implements AuthRepository {
  final activated = <String>[];

  @override
  Future<void> activate({required String token, required String password}) {
    activated.add(token);
    return Completer<void>().future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Finder get _dialogField => find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField));

void main() {
  testWidgets('activate matches design (expired link + validation error)', (tester) async {
    final token = _jwt({'email': _email, 'role': 'student', 'exp': 1700000000});
    await renderScreen(
      tester,
      ActivateScreen(token: token),
      name: 'activate_expired',
      height: 844,
      overrides: await baseOverrides(user: fakeStudent()),
    );
    // A bad link always offers a way to paste a fresh code.
    expect(find.text('I have an activation code'), findsOneWidget);

    // Submitting empty fields shows the red helper, as in the Figma frame.
    await tester.tap(find.text('Activate Account & Sign In'));
    await tester.pump();
    expect(find.text('Please enter 8-50 characters'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/activate.png'));
  });

  testWidgets('activate valid token', (tester) async {
    final token = _jwt({'email': _email, 'role': 'student', 'exp': _future});
    await renderScreen(
      tester,
      ActivateScreen(token: token),
      name: 'activate_valid',
      height: 844,
      overrides: await baseOverrides(user: fakeStudent()),
    );
    expect(find.text('Link Expired or invalid'), findsNothing);
    expect(find.text('I have an activation code'), findsNothing);

    await tester.enterText(find.byType(TextField).at(0), 'Password123');
    await tester.enterText(find.byType(TextField).at(1), 'Password124');
    await tester.tap(find.text('Activate Account & Sign In'));
    await tester.pump();
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('activate without token', (tester) async {
    await renderScreen(
      tester,
      const ActivateScreen(),
      name: 'activate_no_token',
      height: 844,
      overrides: await baseOverrides(user: fakeStudent()),
    );
    expect(find.text('I have an activation code'), findsOneWidget);
  });

  testWidgets('pasting an expired code keeps the paste button (no dead end)', (tester) async {
    await renderScreen(
      tester,
      const ActivateScreen(),
      name: 'activate_no_token',
      height: 844,
      overrides: await baseOverrides(user: fakeStudent()),
    );
    await tester.tap(find.text('I have an activation code'));
    await tester.pumpAndSettle();
    await tester.enterText(_dialogField, _jwt({'email': _email, 'exp': 1700000000}));
    await tester.pump();
    await tester.tap(find.text('Use code'));
    await tester.pumpAndSettle();

    expect(find.text('Link Expired or invalid'), findsOneWidget);
    expect(find.text('I have an activation code'), findsOneWidget);
    expect(find.text(_email), findsOneWidget);
  });

  testWidgets('submit without token prompts for a code, then continues', (tester) async {
    final repo = _FakeAuthRepo();
    await renderScreen(
      tester,
      const ActivateScreen(),
      name: 'activate_no_token',
      height: 844,
      overrides: [...await baseOverrides(user: fakeStudent()), authRepositoryProvider.overrideWithValue(repo)],
    );
    await tester.enterText(find.byType(TextField).at(0), 'Password123');
    await tester.enterText(find.byType(TextField).at(1), 'Password123');
    await tester.tap(find.text('Activate Account & Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Enter activation code'), findsOneWidget);

    final token = _jwt({'email': _email, 'exp': _future});
    await tester.enterText(_dialogField, token);
    await tester.pump();
    await tester.tap(find.text('Use code'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(repo.activated, [token]);
  });

  testWidgets('activate at 320px (no truncation, no orphaned word)', (tester) async {
    await loadAppFonts();
    tester.view.physicalSize = const Size(320, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final token = _jwt({'email': _email, 'role': 'mentor', 'exp': 1700000000});
    await tester.pumpWidget(ProviderScope(
      overrides: await baseOverrides(user: fakeMentor()),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: ActivateScreen(token: token),
      ),
    ));
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Mentor Account Activation & Password Setup'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/activate_320.png'));
  });

  testWidgets('reset password', (tester) async {
    final token = _jwt({'email': _email, 'exp': _future});
    await renderScreen(
      tester,
      ActivateScreen(token: token, isReset: true),
      name: 'activate_reset',
      height: 844,
      overrides: await baseOverrides(user: fakeStudent()),
    );
    expect(find.text('Reset Password & Sign In'), findsOneWidget);
  });
}
