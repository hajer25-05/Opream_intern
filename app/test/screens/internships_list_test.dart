import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/features/internships/domain/entities/opportunity.dart';
import 'package:opream/features/internships/presentation/screens/internships_list_screen.dart';
import 'package:opream/features/internships/presentation/providers/internships_providers.dart';
import 'package:opream/shared/widgets/app_shell.dart';
import 'package:opream/shared/widgets/async_view.dart';
import 'package:opream/shared/widgets/figma_icon.dart';

import '../helpers/render.dart';

/// Mirrors the sample cards of Figma frame 41:457 (typos corrected per spec).
/// createdAt descends in design order so the default "Newest" sort keeps it;
/// the card shows the application deadline.
List<Opportunity> designOpportunities() {
  Opportunity o(String id, String title, String company, String mode, String type, int deadlineDay, int postedDay) =>
      Opportunity(
        id: id,
        title: title,
        companyName: company,
        workMode: mode,
        employmentType: type,
        deadline: DateTime(2026, 12, deadlineDay),
        createdAt: DateTime(2026, 11, postedDay),
      );
  return [
    o('o1', 'Frontend Development Intern', 'Tech Solutions', 'Hybrid', 'Full time', 12, 25),
    o('o2', 'Data Analysis Intern', 'Global Tech', 'Remote', 'Full time', 15, 24),
    o('o3', 'UI/UX Design Intern', 'Creative', 'On-site', 'Part time', 10, 23),
    o('o4', 'Marketing Intern', 'Dright Media', 'Remote', 'Full time', 12, 22),
    o('o5', 'Backend Development Intern', 'IT Core', 'Hybrid', 'Full time', 23, 21),
  ];
}

/// Pushes the screen on top of a dummy route so it shows the back arrow,
/// as in the Figma frame.
class _PushedHost extends StatelessWidget {
  const _PushedHost();

  @override
  Widget build(BuildContext context) => Navigator(
    pages: const [
      MaterialPage(child: SizedBox()),
      MaterialPage(child: InternshipsListScreen()),
    ],
    onDidRemovePage: (_) {},
  );
}

void main() {
  testWidgets('internships_list matches design', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(
      tester,
      const _PushedHost(),
      name: 'internships_list',
      height: 844,
      navTabs: studentTabs,
      navIndex: 2,
      overrides: [...overrides, opportunitiesProvider.overrideWith((ref) async => designOpportunities())],
    );
  });

  testWidgets('internships_list tab root, filtered + bookmarked', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(
      tester,
      const InternshipsListScreen(),
      name: 'internships_list_root',
      height: 844,
      navTabs: studentTabs,
      navIndex: 2,
      overrides: [...overrides, opportunitiesProvider.overrideWith((ref) async => designOpportunities())],
    );
    // Tab root: no back arrow.
    expect(find.bySemanticsLabel('Back'), findsNothing);
    await tester.tap(find.text('Remote').first); // chip row precedes the cards
    await tester.pumpAndSettle();
    expect(find.text('Frontend Development Intern'), findsNothing);
    expect(find.text('Data Analysis Intern'), findsOneWidget);
    expect(find.text('Marketing Intern'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Bookmark').first);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Remove bookmark'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/internships_list_filtered.png'));

    // Search narrows by company (debounced).
    await tester.enterText(find.byType(TextField), 'dright');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Data Analysis Intern'), findsNothing);
    expect(find.text('Marketing Intern'), findsOneWidget);

    // Sort sheet → Title.
    await tester.tap(find.text('All'));
    await tester.enterText(find.byType(TextField), '');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.bySemanticsLabel('Sort'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title'));
    await tester.pumpAndSettle();
    final first = tester.getTopLeft(find.text('Backend Development Intern')).dy;
    final last = tester.getTopLeft(find.text('UI/UX Design Intern')).dy;
    expect(first < last, isTrue);
  });

  testWidgets('internships_list at 320 px keeps tags whole', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    final data = [
      ...designOpportunities(),
      Opportunity(id: 'o6', title: 'Back-End Developer Intern', companyName: 'Acme', createdAt: DateTime(2026, 11, 20)),
      Opportunity(id: 'o7', title: 'Database Intern', companyName: 'Acme', createdAt: DateTime(2026, 11, 19)),
    ];
    await renderScreen(
      tester,
      const InternshipsListScreen(),
      name: 'internships_list_long_titles',
      height: 844,
      navTabs: studentTabs,
      navIndex: 2,
      overrides: [...overrides, opportunitiesProvider.overrideWith((ref) async => data)],
    );
    tester.view.physicalSize = const Size(320, 700);
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/internships_list_320.png'));
    for (final label in ['Full time', 'Part time', 'On-site', 'Hybrid', 'Remote']) {
      final paragraphs = tester.renderObjectList<RenderParagraph>(
        find.descendant(of: find.text(label), matching: find.byType(RichText)),
      );
      for (final p in paragraphs) {
        expect(p.didExceedMaxLines, isFalse, reason: '"$label" is cut off');
      }
    }
    // Category icons from title keywords (hyphenated / compound words too).
    String iconOf(String title) => tester
        .widget<FigmaIcon>(
          find
              .descendant(
                of: find.ancestor(of: find.text(title), matching: find.byType(Stack)).first,
                matching: find.byType(FigmaIcon),
              )
              .first,
        )
        .path;
    expect(iconOf('Frontend Development Intern'), endsWith('file_dock.svg'));
    expect(iconOf('Data Analysis Intern'), endsWith('cat_calendar.svg'));
    expect(iconOf('UI/UX Design Intern'), endsWith('cat_edit.svg'));
    await tester.scrollUntilVisible(find.text('Database Intern'), 200, scrollable: find.byType(Scrollable).last);
    expect(iconOf('Back-End Developer Intern'), endsWith('cat_code.svg'));
    expect(iconOf('Database Intern'), endsWith('cat_calendar.svg'));
  });

  testWidgets('internships_list error state is pull-to-refreshable', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    var calls = 0;
    await renderScreen(
      tester,
      const InternshipsListScreen(),
      name: 'internships_list_error',
      height: 844,
      navTabs: studentTabs,
      navIndex: 2,
      overrides: [
        ...overrides,
        opportunitiesProvider.overrideWith((ref) async {
          calls++;
          throw Exception('offline');
        }),
      ],
    );
    expect(find.byType(ErrorState), findsOneWidget);
    expect(find.ancestor(of: find.byType(ErrorState), matching: find.byType(ListView)), findsOneWidget);
    final before = calls;
    await tester.fling(find.byType(ErrorState), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(calls, greaterThan(before));
  });

  testWidgets('internships_list empty state', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(
      tester,
      const InternshipsListScreen(),
      name: 'internships_list_empty',
      height: 844,
      navTabs: studentTabs,
      navIndex: 2,
      overrides: [...overrides, opportunitiesProvider.overrideWith((ref) async => <Opportunity>[])],
    );
    expect(find.textContaining('No internships are open'), findsOneWidget);
  });
}
