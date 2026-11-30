// Golden-render harness used to compare screens against the Figma frames in
// design/frames/*.png.
//
// Usage (in test/screens/<key>_test.dart):
//
//   testWidgets('login matches design', (tester) async {
//     await renderScreen(tester, const LoginScreen(),
//         name: 'login', height: 844, overrides: [...]);
//   });
//
// Run:  flutter test test/screens/login_test.dart --update-goldens
// Output: test/screens/goldens/login.png (390 x height @1x) — compare it with
// design/frames/56-928.png.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/features/auth/presentation/providers/auth_controller.dart';
import 'package:opream/features/auth/domain/entities/app_user.dart';
import 'package:opream/core/di/core_providers.dart';
import 'package:opream/core/storage/json_cache.dart';
import 'package:opream/core/theme/app_theme.dart';
import 'package:opream/shared/widgets/app_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool _fontsLoaded = false;

Future<void> loadAppFonts() async {
  if (_fontsLoaded) return;
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(rootBundle.load(f));
    }
    await loader.load();
  }

  await load('Inter', [for (final w in [400, 500, 600, 700]) 'assets/fonts/Inter-$w.ttf']);
  await load('JetBrainsMono', ['assets/fonts/JetBrainsMono-400.ttf', 'assets/fonts/JetBrainsMono-500.ttf']);
  // Material icons (for any Icons.* used) — fall back silently if missing.
  try {
    await load('MaterialIcons', ['fonts/MaterialIcons-Regular.otf']);
  } catch (_) {}
  _fontsLoaded = true;
}

/// A fixed signed-in user for screens that read [currentUserProvider].
class FakeAuthController extends AuthController {
  FakeAuthController(this.user);
  final AppUser user;
  @override
  AuthState build() => AuthState(status: AuthStatus.authenticated, user: user);
}

AppUser fakeStudent({String first = 'Sama', String last = 'Ahmed'}) => AppUser(
      id: 'u1',
      firstName: first,
      lastName: last,
      email: 'sama@nub.edu.eg',
      role: UserRole.student,
      rawRole: 'Student',
      department: 'CS',
      universityId: '20210488',
    );

AppUser fakeMentor({String first = 'Ahmed', String last = 'Hassan'}) => AppUser(
      id: 'u2',
      firstName: first,
      lastName: last,
      email: 'ahmed@techsolutions.com',
      role: UserRole.mentor,
      rawRole: 'Mentor',
      title: 'Dr.',
    );

/// Base overrides every screen test needs (cache + signed-in user).
Future<List<Override>> baseOverrides({AppUser? user}) async {
  SharedPreferences.setMockInitialValues({});
  final cache = await JsonCache.create();
  return [
    jsonCacheProvider.overrideWithValue(cache),
    authControllerProvider.overrideWith(() => FakeAuthController(user ?? fakeStudent())),
  ];
}

/// Renders [screen] at 390 x [height] logical px (@1x) and writes/compares
/// `goldens/<name>.png` next to the calling test.
///
/// [navTabs]/[navIndex] wrap the screen with the real bottom nav, as the app
/// shell does. Pass [settle] = false for screens with endless animations.
Future<void> renderScreen(
  WidgetTester tester,
  Widget screen, {
  required String name,
  double height = 844,
  List<Override> overrides = const [],
  List<NavTab>? navTabs,
  int navIndex = 0,
  bool settle = true,
}) async {
  await loadAppFonts();
  // Promo/hi-res export: --dart-define=GOLDEN_DPR=3 --dart-define=GOLDEN_DIR=promo_shots
  final dpr = double.tryParse(const String.fromEnvironment('GOLDEN_DPR', defaultValue: '1')) ?? 1.0;
  tester.view.physicalSize = Size(390 * dpr, height * dpr);
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  Widget body = screen;
  if (navTabs != null) {
    body = Scaffold(
      body: screen,
      bottomNavigationBar: AppBottomNav(tabs: navTabs, currentIndex: navIndex, onTap: (_) {}),
    );
  }

  await tester.pumpWidget(ProviderScope(
    retry: (_, _) => null,
    overrides: overrides,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: body,
    ),
  ));

  // Let futures (fake repos), images and SVGs resolve.
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      final widget = element.widget as Image;
      await precacheImage(widget.image, element);
    }
  });
  if (settle) {
    await tester.pumpAndSettle(const Duration(milliseconds: 50), EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 5));
  } else {
    await tester.pump(const Duration(milliseconds: 300));
  }

  const dir = String.fromEnvironment('GOLDEN_DIR', defaultValue: 'goldens');
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/$name.png'));
}
