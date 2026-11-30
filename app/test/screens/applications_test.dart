import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/core/network/api_exception.dart';
import 'package:opream/features/applications/domain/entities/application.dart';
import 'package:opream/features/applications/presentation/screens/applications_screen.dart';
import 'package:opream/features/applications/presentation/providers/applications_providers.dart';
import 'package:opream/shared/widgets/app_shell.dart';
import 'package:opream/shared/widgets/figma_icon.dart';

import '../helpers/render.dart';

/// Mirrors the sample content of Figma frame 54:946 (typos corrected).
List<Application> _designApps() => [
      Application(
        id: 'a1',
        status: 'Under Review',
        title: 'Frontend Development Intern',
        companyName: 'Tech Solutions',
        createdAt: DateTime(2026, 4, 12),
      ),
      Application(
        id: 'a2',
        status: 'Pending',
        title: 'Data Analysis Intern',
        companyName: 'Global Tech',
        createdAt: DateTime(2026, 4, 8),
      ),
      Application(
        id: 'a3',
        status: 'Rejected',
        title: 'UI/UX Design Intern',
        companyName: 'Creative',
        createdAt: DateTime(2026, 4, 25),
      ),
    ];

void main() {
  testWidgets('applications matches design', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(tester, const ApplicationsScreen(),
        name: 'applications',
        height: 844,
        navTabs: studentTabs,
        navIndex: 3,
        overrides: [...overrides, myApplicationsProvider.overrideWith((ref) async => _designApps())]);
  });

  testWidgets('applications fits a 320 px wide screen', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    final apps = [
      ..._designApps(),
      Application(
        id: 'a6',
        status: 'Pending',
        title: 'Senior Full Stack Software Engineering Intern (Remote, Summer Cohort)',
        companyName: 'An Extremely Long Company Name For Overflow Testing LLC',
        createdAt: DateTime(2026, 9, 30),
      ),
    ];
    await renderScreen(tester, const ApplicationsScreen(),
        name: 'applications_390_pre',
        height: 844,
        navTabs: studentTabs,
        navIndex: 3,
        overrides: [...overrides, myApplicationsProvider.overrideWith((ref) async => apps)]);
    tester.view.physicalSize = const Size(320, 844);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(ApplicationsScreen), matchesGoldenFile('goldens/applications_320.png'));
  });

  testWidgets('applications completed tab (accepted / withdrawn pills)', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    final apps = _allBuckets();
    await renderScreen(tester, const ApplicationsScreen(),
        name: 'applications_completed_pre',
        height: 844,
        navTabs: studentTabs,
        navIndex: 3,
        overrides: [...overrides, myApplicationsProvider.overrideWith((ref) async => apps)]);
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Pending'), findsNothing);
    expect(find.text('Accepted'), findsOneWidget);
    await expectLater(find.byType(ApplicationsScreen), matchesGoldenFile('goldens/applications_completed.png'));
  });

  testWidgets('applications empty state', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(tester, const ApplicationsScreen(),
        name: 'applications_empty',
        height: 844,
        navTabs: studentTabs,
        navIndex: 3,
        overrides: [...overrides, myApplicationsProvider.overrideWith((ref) async => <Application>[])]);
    expect(find.text('No applications yet'), findsOneWidget);
    expect(find.text('Browse internships'), findsOneWidget);
  });

  testWidgets('applications in progress tab shows only non-final buckets', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(tester, const ApplicationsScreen(),
        name: 'applications_inprogress_pre',
        height: 844,
        navTabs: studentTabs,
        navIndex: 3,
        overrides: [...overrides, myApplicationsProvider.overrideWith((ref) async => _allBuckets())]);
    await tester.tap(find.text('In Progress').first);
    await tester.pumpAndSettle();
    // Tab label + one pill.
    expect(find.text('In Progress'), findsNWidgets(2));
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Rejected'), findsNothing);
    expect(find.text('Accepted'), findsNothing);
    expect(find.text('Withdrawn'), findsNothing);
    await expectLater(find.byType(ApplicationsScreen), matchesGoldenFile('goldens/applications_inprogress.png'));
  });

  testWidgets('applications completed tab empty state', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    final pendingOnly = _designApps().take(2).toList();
    await renderScreen(tester, const ApplicationsScreen(),
        name: 'applications_completed_empty_pre',
        height: 844,
        navTabs: studentTabs,
        navIndex: 3,
        overrides: [...overrides, myApplicationsProvider.overrideWith((ref) async => pendingOnly)]);
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(find.text('No completed applications yet'), findsOneWidget);
    expect(find.text('Browse internships'), findsNothing);
    await expectLater(
        find.byType(ApplicationsScreen), matchesGoldenFile('goldens/applications_completed_empty.png'));
  });

  testWidgets('applications error state is pull-to-refreshable', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(tester, const ApplicationsScreen(),
        name: 'applications_error',
        height: 844,
        navTabs: studentTabs,
        navIndex: 3,
        overrides: [
          ...overrides,
          myApplicationsProvider.overrideWith((ref) async => throw ApiException('No internet connection.')),
        ]);
    expect(find.text('No internet connection.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(
      find.ancestor(of: find.text('No internet connection.'), matching: find.byType(Scrollable)),
      findsWidgets,
    );
  });

  testWidgets('badge icon matches whole words only', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    final apps = [
      Application(id: 'b1', status: 'Pending', title: 'Linux Build Systems Intern', companyName: 'Kernel Co'),
      Application(id: 'b2', status: 'Pending', title: 'Frontend UI Developer', companyName: 'Pixel'),
      Application(id: 'b3', status: 'Pending', title: 'Software Quality Intern', companyName: 'QA Labs'),
    ];
    await renderScreen(tester, const ApplicationsScreen(),
        name: 'applications_badges',
        height: 844,
        navTabs: studentTabs,
        navIndex: 3,
        overrides: [...overrides, myApplicationsProvider.overrideWith((ref) async => apps)]);
    String iconOf(String title) {
      final card = find.ancestor(of: find.text(title), matching: find.byType(InkWell)).first;
      return tester.widget<FigmaIcon>(find.descendant(of: card, matching: find.byType(FigmaIcon))).path;
    }

    expect(iconOf('Linux Build Systems Intern'), endsWith('file_dock.svg'));
    expect(iconOf('Frontend UI Developer'), endsWith('edit_pencil.svg')); // same order as internships list
    expect(iconOf('Software Quality Intern'), endsWith('cat_code.svg'));
  });
}

List<Application> _allBuckets() => [
      ..._designApps(),
      Application(
        id: 'a4',
        status: 'Accepted',
        title: 'Backend Developer Intern',
        companyName: 'Cloud Systems',
        createdAt: DateTime(2026, 3, 30),
      ),
      Application(
        id: 'a5',
        status: 'Withdrawn',
        title: 'Digital Marketing Intern',
        companyName: 'Brandly',
        createdAt: DateTime(2026, 3, 2),
      ),
    ];
