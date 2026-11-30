import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/features/applications/domain/entities/application.dart';
import 'package:opream/features/applications/domain/entities/interview.dart';
import 'package:opream/features/applications/domain/entities/offer.dart';
import 'package:opream/core/theme/app_theme.dart';
import 'package:opream/features/applications/presentation/screens/application_details_screen.dart';
import 'package:opream/features/applications/presentation/providers/applications_providers.dart';
import 'package:opream/shared/widgets/app_shell.dart';

import '../helpers/render.dart';

Application _app({
  String id = 'a1',
  required String status,
  DateTime? examCompletedAt,
  DateTime? updatedAt,
  String? examId = 'e1',
}) => Application(
  id: id,
  status: status,
  title: 'Frontend Development Intern',
  companyName: 'Tech Solutions',
  createdAt: DateTime(2026, 4, 2),
  updatedAt: updatedAt,
  examId: examId,
  examCompletedAt: examCompletedAt,
);

Future<List<Override>> _overrides(Application app, List<Interview> interviews, List<Offer> offers) async => [
  ...await baseOverrides(user: fakeStudent()),
  myApplicationsProvider.overrideWith((ref) async => [app]),
  myInterviewsProvider.overrideWith((ref) async => interviews),
  myOffersProvider.overrideWith((ref) async => offers),
];

Future<void> _render(
  WidgetTester tester,
  String name, {
  required Application app,
  List<Interview> interviews = const [],
  List<Offer> offers = const [],
}) async {
  await renderScreen(
    tester,
    const ApplicationDetailsScreen(applicationId: 'a1'),
    name: name,
    height: 844,
    navTabs: studentTabs,
    navIndex: 3,
    overrides: await _overrides(app, interviews, offers),
  );
}

/// Same as the shared harness, but at a custom width (renderScreen is 390-only).
Future<void> _renderAt(
  WidgetTester tester,
  String name, {
  required double width,
  required Application app,
  List<Interview> interviews = const [],
  List<Offer> offers = const [],
}) async {
  await loadAppFonts();
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final overrides = await _overrides(app, interviews, offers);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: overrides,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: Scaffold(
          body: const ApplicationDetailsScreen(applicationId: 'a1'),
          bottomNavigationBar: AppBottomNav(tabs: studentTabs, currentIndex: 3, onTap: (_) {}),
        ),
      ),
    ),
  );
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
}

/// Painted slot of a stepper label (the FittedBox that bounds/scales it).
Rect _slot(WidgetTester tester, String label) =>
    tester.getRect(find.ancestor(of: find.text(label), matching: find.byType(FittedBox)).first);

void _expectNoLabelOverlap(WidgetTester tester, List<String> labels) {
  for (var i = 1; i < labels.length; i++) {
    expect(_slot(tester, labels[i - 1]).right, lessThanOrEqualTo(_slot(tester, labels[i]).left));
  }
}

Interview _interview(String status) =>
    Interview(id: 'i1', status: status, applicationId: 'a1', scheduledAt: DateTime(2026, 4, 20, 11));

void main() {
  testWidgets('application_details matches design', (tester) async {
    await _render(
      tester,
      'application_details',
      app: _app(status: 'assessment_completed', examCompletedAt: DateTime(2026, 4, 15, 10)),
      interviews: [_interview('Confirmed')],
    );
  });

  testWidgets('application_details interview stage (confirm)', (tester) async {
    await _render(
      tester,
      'application_details_interview',
      app: _app(status: 'interview', examCompletedAt: DateTime(2026, 4, 15, 10)),
      interviews: [_interview('Scheduled')],
    );
    expect(find.text('Confirm'), findsOneWidget);
  });

  testWidgets('application_details offer (accept / decline)', (tester) async {
    await _render(
      tester,
      'application_details_offer',
      app: _app(status: 'offer', examCompletedAt: DateTime(2026, 4, 15, 10), updatedAt: DateTime(2026, 4, 25)),
      interviews: [_interview('Completed')],
      offers: [Offer(id: 'o1', status: 'Pending', applicationId: 'a1', expiresAt: DateTime(2026, 5, 2))],
    );
  });

  testWidgets('application_details assessment pending', (tester) async {
    await _render(tester, 'application_details_pending', app: _app(status: 'shortlisted'));
  });

  testWidgets('application_details 320px: stepper labels do not overlap', (tester) async {
    await _renderAt(
      tester,
      'application_details_320',
      width: 320,
      app: _app(status: 'interview', examCompletedAt: DateTime(2026, 4, 15, 10)),
      interviews: [_interview('Scheduled')],
    );
    _expectNoLabelOverlap(tester, ['Application', 'Assessment', 'Interview', 'Result']);
  });

  testWidgets('application_details 320px rejected', (tester) async {
    await _renderAt(
      tester,
      'application_details_320_rejected',
      width: 320,
      app: _app(status: 'rejected', examCompletedAt: DateTime(2026, 4, 15, 10), updatedAt: DateTime(2026, 4, 25)),
      interviews: [_interview('Completed')],
    );
    _expectNoLabelOverlap(tester, ['Application', 'Assessment', 'Interview', 'Rejected']);
  });

  testWidgets('unconfirmed interview still offers Confirm', (tester) async {
    await _render(
      tester,
      'application_details_unconfirmed',
      app: _app(status: 'interview', examCompletedAt: DateTime(2026, 4, 15, 10)),
      interviews: [_interview('Unconfirmed')],
    );
    expect(find.text('Confirm'), findsOneWidget);
    expect(find.textContaining('Confirmed'), findsNothing);
  });

  testWidgets('missing application shows not-found state', (tester) async {
    await renderScreen(
      tester,
      const ApplicationDetailsScreen(applicationId: 'a1'),
      name: 'application_details_not_found',
      navTabs: studentTabs,
      navIndex: 3,
      overrides: await _overrides(_app(id: 'other', status: 'interview'), const [], const []),
    );
    expect(find.text('Application not found'), findsOneWidget);
    expect(find.text('Back to applications'), findsOneWidget);
    expect(find.textContaining('Something went wrong'), findsNothing);
  });
}
