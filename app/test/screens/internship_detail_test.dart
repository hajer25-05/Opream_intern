import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/features/applications/domain/entities/application.dart';
import 'package:opream/features/internships/domain/entities/opportunity.dart';
import 'package:opream/features/internships/di/internships_di.dart';
import 'package:opream/features/internships/domain/repositories/internships_repository.dart';
import 'package:opream/core/theme/app_theme.dart';
import 'package:opream/features/internships/presentation/screens/internship_detail_screen.dart';
import 'package:opream/features/applications/presentation/providers/applications_providers.dart';
import 'package:opream/features/internships/presentation/providers/internships_providers.dart';
import 'package:opream/shared/widgets/app_shell.dart';

import '../helpers/render.dart';

Opportunity _opp({
  List<OpportunityTrack> tracks = const [],
  String title = 'Frontend Development Intern',
  String durationText = '3 months',
  String? description,
}) => Opportunity(
  id: 'opp1',
  title: title,
  companyName: 'Tech Solutions',
  workMode: 'hybrid',
  employmentType: 'full_time',
  durationText: durationText,
  departments: const [
    'Computer Science',
    'Information Technology',
    'Information Systems',
    'Computer Engineering',
    'and related departments',
  ],
  description:
      description ??
      'Academic levels: University students and recent graduates; exact eligible levels to be '
          'confirmed.\n'
          'Minimum GPA: Not specified.\n'
          'Required skills: Basic computer skills, logical thinking, and willingness to learn web development.\n'
          'Programming knowledge: Basic HTML, CSS, and JavaScript is recommended.',
  status: 'open',
  tracks: tracks,
);

final _twoTracks = [
  OpportunityTrack(id: 't1', title: 'Frontend (React)', seats: 10, seatsLeft: 4),
  OpportunityTrack(id: 't2', title: 'Frontend (Flutter Web)', seats: 6, seatsLeft: 0),
];

/// Records apply() calls instead of hitting the network.
class _FakeInternshipsRepo implements InternshipsRepository {
  _FakeInternshipsRepo();
  final calls = <(String, String?)>[];

  @override
  Future<void> apply(String opportunityId, {String? trackId}) async => calls.add((opportunityId, trackId));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Pumps the screen at an arbitrary size (renderScreen is fixed at 390 wide).
Future<void> _pump(WidgetTester tester, List<Override> overrides, {double width = 390, double height = 844}) async {
  await loadAppFonts();
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: overrides,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const InternshipDetailScreen(opportunityId: 'opp1'),
      ),
    ),
  );
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

FilledButton _button(WidgetTester tester) => tester.widget<FilledButton>(find.byType(FilledButton));

void main() {
  testWidgets('internship_detail matches design', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(
      tester,
      const InternshipDetailScreen(opportunityId: 'opp1'),
      name: 'internship_detail',
      height: 844,
      navTabs: studentTabs,
      navIndex: 2,
      overrides: [
        ...overrides,
        opportunityProvider('opp1').overrideWith((ref) async => _opp()),
        myApplicationsProvider.overrideWith((ref) async => <Application>[]),
      ],
    );
    expect(find.text('Apply Now'), findsOneWidget);
    expect(_button(tester).onPressed, isNotNull);
  });

  testWidgets('internship_detail view application', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(
      tester,
      const InternshipDetailScreen(opportunityId: 'opp1'),
      name: 'internship_detail_view_application',
      height: 844,
      navTabs: studentTabs,
      navIndex: 2,
      overrides: [
        ...overrides,
        opportunityProvider('opp1').overrideWith((ref) async => _opp()),
        myApplicationsProvider.overrideWith(
          (ref) async => [Application(id: 'app1', status: 'Submitted', opportunityId: 'opp1')],
        ),
      ],
    );
    expect(find.text('View Application'), findsOneWidget);
    expect(_button(tester).onPressed, isNotNull);
  });

  testWidgets('internship_detail track picker', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await _pump(tester, [
      ...overrides,
      opportunityProvider('opp1').overrideWith((ref) async => _opp(tracks: _twoTracks)),
      myApplicationsProvider.overrideWith((ref) async => <Application>[]),
    ]);
    await tester.tap(find.text('Apply Now'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a track'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/internship_detail_tracks.png'));
  });

  testWidgets('internship_detail apply flow: track -> apply -> invalidate -> Applied', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    final repo = _FakeInternshipsRepo();
    var appsFetches = 0;
    await _pump(tester, [
      ...overrides,
      internshipsRepositoryProvider.overrideWithValue(repo),
      opportunityProvider('opp1').overrideWith((ref) async => _opp(tracks: _twoTracks)),
      myApplicationsProvider.overrideWith((ref) async {
        appsFetches++;
        return <Application>[];
      }),
    ]);
    expect(appsFetches, 1);

    await tester.tap(find.text('Apply Now'));
    await tester.pumpAndSettle();
    // The full track is not selectable.
    await tester.tap(find.text('Frontend (Flutter Web)'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a track'), findsOneWidget);
    expect(repo.calls, isEmpty);

    await tester.tap(find.text('Frontend (React)'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(repo.calls, [('opp1', 't1')]);
    expect(appsFetches, 2, reason: 'myApplicationsProvider is invalidated and refetched');
    expect(find.text('Applied'), findsOneWidget);
    expect(_button(tester).onPressed, isNull);
    expect(find.text('Application submitted'), findsOneWidget);
  });

  testWidgets('internship_detail all tracks full -> No seats left', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await _pump(tester, [
      ...overrides,
      opportunityProvider('opp1').overrideWith(
        (ref) async => _opp(tracks: [OpportunityTrack(id: 't1', title: 'Frontend', seats: 5, seatsLeft: 0)]),
      ),
      myApplicationsProvider.overrideWith((ref) async => <Application>[]),
    ]);
    expect(find.text('No seats left'), findsOneWidget);
    expect(_button(tester).onPressed, isNull);
  });

  testWidgets('internship_detail apply disabled while applications load', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await _pump(tester, [
      ...overrides,
      opportunityProvider('opp1').overrideWith((ref) async => _opp()),
      myApplicationsProvider.overrideWith((ref) => Completer<List<Application>>().future),
    ]);
    expect(find.text('Apply Now'), findsNothing);
    expect(_button(tester).onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('internship_detail error state with retry', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    var fetches = 0;
    await _pump(tester, [
      ...overrides,
      opportunityProvider('opp1').overrideWith((ref) async {
        fetches++;
        throw Exception('boom');
      }),
      myApplicationsProvider.overrideWith((ref) async => <Application>[]),
    ]);
    expect(find.text('Try again'), findsOneWidget);
    expect(fetches, 1);
    await tester.tap(find.text('Try again'));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(fetches, 2);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('internship_detail long strings at 320 px', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await _pump(tester, width: 320, height: 760, [
      ...overrides,
      opportunityProvider('opp1').overrideWith(
        (ref) async => _opp(
          title: 'Senior Frontend and Mobile Cross-Platform Development Intern (Flutter / React Native)',
          durationText: '6 months (with possible extension to twelve months)',
          // Single-line description: split into sentences, not after abbreviations.
          description:
              'Build UI with modern tools, e.g. React and Flutter. Expect approx. 3 code reviews a week. '
              'Open to B.Sc. Computer Science students.',
        ),
      ),
      myApplicationsProvider.overrideWith((ref) async => <Application>[]),
    ]);
    expect(tester.takeException(), isNull);
    expect(find.text('• Build UI with modern tools, e.g. React and Flutter.'), findsOneWidget);
    expect(find.text('• Expect approx. 3 code reviews a week.'), findsOneWidget);
    expect(find.text('• Open to B.Sc. Computer Science students.'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/internship_detail_320_long.png'));
  });

  testWidgets('internship_detail empty title renders no blank band', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await _pump(tester, [
      ...overrides,
      opportunityProvider('opp1').overrideWith((ref) async => _opp(title: '  ')),
      myApplicationsProvider.overrideWith((ref) async => <Application>[]),
    ]);
    final heroBottom = tester.getBottomLeft(find.byType(ClipRRect).first).dy;
    final companyTop = tester.getTopLeft(find.text('Tech Solutions')).dy;
    expect(companyTop - heroBottom, lessThan(30));
  });
}
