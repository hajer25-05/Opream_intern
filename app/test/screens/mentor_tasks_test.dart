import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/features/placements/domain/entities/placement.dart';
import 'package:opream/features/tasks/domain/entities/task_item.dart';
import 'package:opream/features/tasks/domain/entities/task_submission.dart';
import 'package:opream/features/tasks/domain/entities/mentor_task_entry.dart';
import 'package:opream/features/placements/data/models/placement_models.dart';
import 'package:opream/features/placements/presentation/providers/placements_providers.dart';
import 'package:opream/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:opream/features/tasks/presentation/screens/mentor_tasks_screen.dart';
import 'package:opream/shared/widgets/app_shell.dart';

import '../helpers/render.dart';

// Fixed "now" so relative labels match the design: Thursday 14:00.
final _now = DateTime(2026, 11, 26, 14, 0);

Placement _p(String id, String name, String company, {String gender = 'male'}) => placementFromJson({
      'id': id,
      'status': 'Active',
      'student': {'id': 's$id', 'name': name, 'gender': gender, 'userId': 'u$id'},
      'company': {'name': company, 'city': 'Beni Suef'},
    });

TaskItem _t(String id, String title, {String description = '', DateTime? due}) => TaskItem(
      id: id,
      title: title,
      description: description,
      dueDate: due ?? _now.add(const Duration(days: 5)),
      maxScore: 100,
      weight: 20,
    );

TaskSubmission _s(String id, Placement p, String taskId,
        {required String value, required DateTime at, String status = 'submitted', num? score, String? feedback}) =>
    TaskSubmission(
      id: id,
      taskId: taskId,
      student: p.student,
      kind: 'text',
      value: value,
      submittedAt: at,
      status: status,
      score: score,
      feedback: feedback,
    );

List<MentorTaskEntry> _designEntries() {
  final ahmed = _p('1', 'Ahmed Mohamed', 'Tech Solutions');
  final sara = _p('2', 'Sara Ali', 'Global Tech', gender: 'female');
  final omar = _p('3', 'Omar Mohamed', 'Creative Studio');
  final others = [
    _p('4', 'Nour Khaled', 'Apex Systems', gender: 'female'),
    _p('5', 'Youssef Adel', 'Tech Solutions'),
    _p('6', 'Mariam Hany', 'Global Tech', gender: 'female'),
    _p('7', 'Karim Samir', 'Apex Systems'),
  ];
  final everyone = [ahmed, sara, omar, ...others];
  const openTitles = ['Weekly Progress Log', 'REST API Integration Tests', 'Dashboard Wireframes', 'SQL Reporting Queries'];

  final tA = _t('tA', 'Module 3: React Router & Protected Auth Routes');
  final tB = _t('tB', 'Data Cleaning & EDA Pipeline with Pandas');
  final tC = _t('tC', 'Figma High-Fidelity Prototype - Checkout Flow',
      description: 'Expected milestone delivery: 8 interactive frames including responsive cart drawer and guest '
          'checkout.',
      due: DateTime(2026, 11, 24, 23, 59));

  return [
    MentorTaskEntry(task: tA, placement: ahmed, submissions: [
      _s('a1', ahmed, 'tA',
          value: 'Implemented JWT refresh tokens and role-based redirect guards.',
          at: _now.subtract(const Duration(hours: 2))),
    ]),
    MentorTaskEntry(task: tB, placement: sara, submissions: [
      _s('b0', sara, 'tB',
          value: 'First pass of the cleaning notebook.',
          at: DateTime(2026, 11, 22, 18, 0),
          status: 'revision_requested',
          feedback: 'Handle the missing values instead of dropping rows.'),
      _s('b1', sara, 'tB',
          value: 'Cleaned dataset with missing value imputation and distribution plots.',
          at: DateTime(2026, 11, 26, 9, 15)),
    ]),
    MentorTaskEntry(task: tC, placement: omar, submissions: const []),
    // 7 more open (not yet submitted) tasks -> "Assigned (8)".
    for (var i = 0; i < 7; i++)
      MentorTaskEntry(
        task: _t('o$i', openTitles[i % 4],
            description: 'Submit the deliverable with a short summary of what you built.',
            due: _now.add(Duration(days: 2 + i))),
        placement: others[i % others.length],
        submissions: const [],
      ),
    // 19 graded submissions -> "Approved (19)".
    for (var i = 0; i < 19; i++)
      MentorTaskEntry(
        task: _t('g$i', 'Module ${i % 3 + 1}: Sprint Deliverable ${i + 1}'),
        placement: everyone[i % 7],
        submissions: [
          _s('g$i', everyone[i % 7], 'g$i',
              value: 'https://github.com/nub-interns/sprint-${i + 1}',
              at: _now.subtract(Duration(days: i + 1)),
              status: 'graded',
              score: 80 + i % 20,
              feedback: 'Solid work: clean structure and good commit history.'),
        ],
      ),
  ];
}

void main() {
  setUp(() => mentorTasksNow = () => _now);

  testWidgets('mentor_tasks matches design', (tester) async {
    final overrides = await baseOverrides(user: fakeMentor());
    await renderScreen(tester, const MentorTasksScreen(),
        name: 'mentor_tasks',
        height: 1209,
        navTabs: mentorTabs,
        navIndex: 3,
        overrides: [
          ...overrides,
          mentorTaskEntriesProvider.overrideWith((ref) async => _designEntries()),
          mentorPlacementsProvider.overrideWith((ref) async => <Placement>[]),
        ]);

    // Assigned tab (overdue card first).
    await tester.tap(find.text('Assigned (8)'));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/mentor_tasks_assigned.png'));

    // Approved tab.
    await tester.tap(find.text('Approved (19)'));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/mentor_tasks_approved.png'));

    // Review sheet on the resubmitted card (shows feedback history).
    await tester.tap(find.text('Pending Review (2)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review').at(1));
    await tester.pumpAndSettle();
    expect(find.text('Feedback history'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/mentor_tasks_review_sheet.png'));
  });

  testWidgets('mentor_tasks narrow screen with long company names', (tester) async {
    final longCity = placementFromJson({
      'id': '9',
      'status': 'Active',
      'student': {'id': 's9', 'name': 'Abdelrahman Mostafa Elsayed', 'gender': 'male', 'userId': 'u9'},
      'company': {
        'name': 'International Technology Solutions Holding Company',
        'city': 'Beni Suef Governorate New City',
      },
    });
    final entries = [
      MentorTaskEntry(
        task: _t('n1', 'Module 3: React Router & Protected Auth Routes'),
        placement: longCity,
        submissions: [
          _s('n1', longCity, 'n1', value: 'Implemented JWT refresh tokens.', at: _now.subtract(const Duration(hours: 2))),
        ],
      ),
      MentorTaskEntry(
        task: _t('n2', 'Figma High-Fidelity Prototype - Checkout Flow',
            description: 'Expected milestone delivery: 8 interactive frames.', due: DateTime(2026, 10, 1, 12)),
        placement: longCity,
        submissions: const [],
      ),
    ];
    final overrides = await baseOverrides(user: fakeMentor());
    await renderScreen(tester, const MentorTasksScreen(),
        name: 'mentor_tasks_long_names',
        height: 900,
        navTabs: mentorTabs,
        navIndex: 3,
        overrides: [
          ...overrides,
          mentorTaskEntriesProvider.overrideWith((ref) async => entries),
          mentorPlacementsProvider.overrideWith((ref) async => <Placement>[]),
        ]);
    tester.view.physicalSize = const Size(320, 900);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/mentor_tasks_narrow.png'));

    await tester.tap(find.text('Assigned (1)'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Target deadline was Thu, Oct 1'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/mentor_tasks_narrow_assigned.png'));
  });

  testWidgets('mentor_tasks empty state', (tester) async {
    final overrides = await baseOverrides(user: fakeMentor());
    await renderScreen(tester, const MentorTasksScreen(),
        name: 'mentor_tasks_empty',
        height: 844,
        navTabs: mentorTabs,
        navIndex: 3,
        overrides: [
          ...overrides,
          mentorTaskEntriesProvider.overrideWith((ref) async => <MentorTaskEntry>[]),
          mentorPlacementsProvider.overrideWith((ref) async => <Placement>[]),
        ]);
  });
}
