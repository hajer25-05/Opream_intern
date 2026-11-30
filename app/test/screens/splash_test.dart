import 'package:flutter_test/flutter_test.dart';
import 'package:opream/features/auth/presentation/screens/splash_screen.dart';
import 'package:opream/shared/widgets/app_shell.dart';

import '../helpers/render.dart';

void main() {
  testWidgets('splash + student nav render', (tester) async {
    await renderScreen(tester, const SplashScreen(),
        name: 'harness_check', overrides: await baseOverrides(), navTabs: studentTabs, settle: false);
  });
}
