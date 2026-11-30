import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/core/network/api_exception.dart';
import 'package:opream/features/applications/domain/entities/application.dart';
import 'package:opream/features/exams/domain/entities/exam.dart';
import 'package:opream/features/exams/domain/entities/exam_result.dart';
import 'package:opream/features/exams/domain/entities/student_exam_entry.dart';
import 'package:opream/features/exams/presentation/screens/exam_intro_screen.dart';
import 'package:opream/features/exams/presentation/screens/exams_screen.dart';
import 'package:opream/features/applications/presentation/providers/applications_providers.dart';
import 'package:opream/features/exams/presentation/providers/exams_providers.dart';
import 'package:opream/shared/widgets/app_shell.dart';

import '../helpers/render.dart';

List<ExamQuestion> _questions(String section, int n, QuestionType type) => [
      for (var i = 0; i < n; i++)
        ExamQuestion(id: '$section-$i', text: 'Q$i', type: type, points: 4, section: section),
    ];

Exam _designExam({String id = 'e1', bool submitted = false}) => Exam(
      id: id,
      title: 'Technical Assessment',
      durationMinutes: 45,
      passMark: 70,
      companyName: 'Tech Solutions',
      opportunityTitle: 'Frontend Development Intern',
      submitted: submitted,
      questions: [
        ..._questions('Core Web Fundamentals', 15, QuestionType.mcq),
        ..._questions('Code Snippet Debugging', 5, QuestionType.mcq),
        ..._questions('UI/UX & Responsive Layouts', 5, QuestionType.mcq),
      ],
      // Mapped from the payload's `sections[]` (lower-cased title -> description).
      sectionDescriptions: const {
        'core web fundamentals':
            'Multiple choice targeting HTML5 semantic nodes, modern CSS3 styling engines, and ES6+ JavaScript async patterns.',
        'code snippet debugging':
            'Spotting runtime bugs, hooks dependencies, and state re-rendering bottlenecks in real-world React component snippets.',
        'ui/ux & responsive layouts':
            'Predicting CSS Flexbox wrap behaviors, Grid template area allocations, and mobile viewport breakpoint logic.',
      },
    );

/// `GET /api/exams/{id}/result` for an exam that was never submitted (404).
Future<ExamResult> _noResult(Ref ref) async => throw ApiException('Not found', statusCode: 404);

Application _app(String id, String examId, String title, String company,
        {DateTime? completed, String status = 'Exam Scheduled'}) =>
    Application(
      id: id,
      status: status,
      examId: examId,
      title: title,
      companyName: company,
      createdAt: DateTime(2026, 4, 12),
      examCompletedAt: completed,
    );

GestureTapCallback? _ctaTap(WidgetTester tester, String label) => tester
    .widget<InkWell>(find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first)
    .onTap;

Future<void> _renderIntro(
  WidgetTester tester, {
  required String name,
  required Exam exam,
  List<Application> apps = const [],
  Future<ExamResult> Function(Ref ref) result = _noResult,
  bool nav = true,
}) async {
  final overrides = await baseOverrides(user: fakeStudent(first: 'Sara', last: 'Ahmed Mahmoud'));
  await renderScreen(tester, const ExamIntroScreen(examId: 'e1'),
      name: name,
      height: 941,
      navTabs: nav ? studentTabs : null,
      navIndex: 1,
      overrides: [
        ...overrides,
        examProvider('e1').overrideWith((ref) async => exam),
        examResultProvider('e1').overrideWith(result),
        myApplicationsProvider.overrideWith((ref) async => apps),
      ]);
}

final _designApp = _app('a1', 'e1', 'Frontend Development Intern', 'Tech Solutions');

void main() {
  testWidgets('exam_intro matches design', (tester) async {
    await _renderIntro(tester, name: 'exam_intro', exam: _designExam(), apps: [_designApp]);
    // The agreement row and CTA scroll with the content (not pinned).
    expect(find.text('Start Assessment'), findsOneWidget);
  });

  testWidgets('exam_intro full frame (no nav) matches design', (tester) async {
    await _renderIntro(tester, name: 'exam_intro_full', exam: _designExam(), apps: [_designApp], nav: false);
    expect(_ctaTap(tester, 'Start Assessment'), isNull, reason: 'disabled until the box is ticked');
    await tester.tap(find.textContaining('I hereby confirm', findRichText: true));
    await tester.pump();
    expect(_ctaTap(tester, 'Start Assessment'), isNotNull);
  });

  testWidgets('exam_intro submitted state', (tester) async {
    await _renderIntro(tester, name: 'exam_intro_submitted', exam: _designExam(submitted: true));
    expect(find.text('View Result'), findsOneWidget);
  });

  testWidgets('exam_intro: application past the exam stage shows View Result', (tester) async {
    await _renderIntro(tester,
        name: 'exam_intro_past_stage',
        exam: _designExam(),
        apps: [_app('a1', 'e1', 'Frontend Development Intern', 'Tech Solutions', status: 'Interview Scheduled')]);
    expect(find.text('View Result'), findsOneWidget);
    expect(find.text('Start Assessment'), findsNothing);
  });

  testWidgets('exam_intro: result endpoint returning a result shows View Result', (tester) async {
    await _renderIntro(tester,
        name: 'exam_intro_has_result',
        exam: _designExam(),
        result: (ref) async => ExamResult(score: 80, maxScore: 100, status: 'graded'));
    expect(find.text('View Result'), findsOneWidget);
  });

  testWidgets('exam_intro: exam with no questions cannot be started', (tester) async {
    await _renderIntro(tester,
        name: 'exam_intro_empty',
        exam: Exam(id: 'e1', title: '', durationMinutes: 0, questions: const []),
        apps: [_designApp]);
    expect(find.text('Not published'), findsOneWidget);
    expect(find.text('Frontend Development Intern Assessment'), findsOneWidget, reason: 'title fallback');
    await tester.tap(find.textContaining('I hereby confirm', findRichText: true));
    await tester.pump();
    expect(_ctaTap(tester, 'Unavailable'), isNull);
  });

  testWidgets('exam_intro: long company / role at 320 px does not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final overrides = await baseOverrides(user: fakeStudent(first: 'Sara', last: 'Ahmed Mahmoud'));
    final exam = Exam(
      id: 'e1',
      title: 'Technical Assessment',
      durationMinutes: 45,
      passMark: 70,
      companyName: 'International Business Machines Corporation Egypt Branch',
      opportunityTitle: 'Senior Frontend Development and Accessibility Engineering Intern',
      questions: _questions('Core Web Fundamentals', 5, QuestionType.mcq),
    );
    await tester.pumpWidget(ProviderScope(
      retry: (_, _) => null,
      overrides: [
        ...overrides,
        examProvider('e1').overrideWith((ref) async => exam),
        examResultProvider('e1').overrideWith(_noResult),
        myApplicationsProvider.overrideWith((ref) async => const <Application>[]),
      ],
      child: const MaterialApp(home: ExamIntroScreen(examId: 'e1')),
    ));
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    expect(find.text('Technical Assessment'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('exams list', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    final a1 = _app('a1', 'e1', 'Frontend Development Intern', 'Tech Solutions');
    final a2 = _app('a2', 'e2', 'Data Analysis Intern', 'Global Tech');
    final a3 = _app('a3', 'e3', 'UI/UX Design Intern', 'Creative', completed: DateTime(2026, 4, 25));
    final entries = [
      StudentExamEntry(examId: 'e1', application: a1, exam: _designExam()),
      StudentExamEntry(
        examId: 'e2',
        application: a2,
        exam: Exam(
          id: 'e2',
          title: 'Data Analysis Assessment',
          durationMinutes: 60,
          companyName: 'Global Tech',
          opportunityTitle: 'Data Analysis Intern',
          startsAt: DateTime(2030, 5, 3, 10),
          questions: _questions('SQL', 20, QuestionType.mcq),
        ),
      ),
      StudentExamEntry(
        examId: 'e3',
        application: a3,
        exam: Exam(
          id: 'e3',
          title: 'UI/UX Design Challenge',
          durationMinutes: 30,
          companyName: 'Creative',
          opportunityTitle: 'UI/UX Design Intern',
          questions: _questions('Design', 12, QuestionType.mcq),
        ),
      ),
    ];
    await renderScreen(tester, const ExamsScreen(),
        name: 'exams_list',
        height: 844,
        navTabs: studentTabs,
        navIndex: 1,
        overrides: [...overrides, myExamsProvider.overrideWith((ref) async => entries)]);
    // Available exam with no end date: no misleading (application) date.
    expect(find.text('Apr 12,2026'), findsNothing);
    expect(find.textContaining('Submitted Apr'), findsOneWidget);
  });

  testWidgets('exams list empty', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(tester, const ExamsScreen(),
        name: 'exams_list_empty',
        height: 844,
        navTabs: studentTabs,
        navIndex: 1,
        overrides: [...overrides, myExamsProvider.overrideWith((ref) async => <StudentExamEntry>[])]);
  });
}
