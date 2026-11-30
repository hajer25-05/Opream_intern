import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opream/features/exams/domain/entities/exam.dart';
import 'package:opream/features/exams/domain/entities/exam_result.dart';
import 'package:opream/features/exams/di/exams_di.dart';
import 'package:opream/features/exams/domain/repositories/exams_repository.dart';
import 'package:opream/core/router/routes.dart';
import 'package:opream/core/theme/app_theme.dart';
import 'package:opream/features/exams/presentation/screens/exam_result_screen.dart';
import 'package:opream/features/exams/presentation/screens/exam_take_screen.dart';
import 'package:opream/features/exams/presentation/providers/exams_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/render.dart';

const _examId = 'e1';

/// Pinned clock: every countdown is computed against this instant.
final _now = DateTime(2026, 11, 29, 10);
DateTime _clock() => _now;

ExamQuestion _filler(int i) => ExamQuestion(
      id: 'q$i',
      text: 'Sample question $i?',
      type: QuestionType.mcq,
      options: const ['Option one', 'Option two', 'Option three', 'Option four'],
      points: 2,
    );

// 70:1830
final _q1 = ExamQuestion(
  id: 'q1',
  text: 'In React 18, which hook would you use to perform side effects such as fetching data from the NUB '
      'Career API, and how do you ensure it only runs once on initial component mount?',
  type: QuestionType.mcq,
  points: 2,
  code: 'useEffect(() => {\n  fetchStudentProfile(studentId);\n}, [/* dependency array */]);',
  codeFileName: 'App.jsx',
  options: const [
    'Pass no dependency array at all.',
    'Pass an empty dependency array `[]`.',
    'Return a cleanup function inside the hook.',
    'Use `useMemo` instead with a callback listener.',
  ],
);

// 71:3218
final _q3 = ExamQuestion(
  id: 'q3',
  text: 'When applying `box-sizing: border-box` to an element, which calculation determines its rendered '
      'total width?',
  type: QuestionType.mcq,
  points: 2,
  imageUrl: 'assets/figma/exam_question/box_model_diagram.png',
  // 71:3543 diagram header: title + formula.
  codeFileName: 'Box-Sizing: border-box\nArchitecture',
  code: 'renderedWidth =\nspecified width',
  hint: 'Padding and Border absorb inwards without expanding the final container width.',
  options: const [
    'width + padding-left + padding-right + border-left + border-right',
    'width + margin-left + margin-right',
    'The specified width includes content, padding, and border, keeping outer dimensions fixed.',
    'width + padding only, excluding border calculations.',
  ],
);

// 72:5266
final _q9 = ExamQuestion(
  id: 'q9',
  text: 'Which CSS selector has the highest specificity weight according to W3C calculation rules?\n\n'
      'Evaluate the ID, class/attribute/pseudo-class, and type selector vectors to determine precedence '
      'hierarchy.',
  type: QuestionType.mcq,
  points: 2,
  codeLanguage: 'selectors',
  code: 'Selector 1: #nav-item .active\n'
      'Selector 2: div.header > ul li:first-child a\n'
      'Selector 3: button[type="submit"]:hover\n'
      'Selector 4: body #app .modal.show',
  options: const [
    'div.header > ul li:first-child a\nSpecificity: (0, 0, 2, 4)',
    'button[type="submit"]:hover\nSpecificity: (0, 0, 2, 1)',
    'body #app .modal.show\nSpecificity: (0, 1, 2, 1) • 1 ID, 2 Classes, 1 Element',
    '#nav-item .active\nSpecificity: (0, 1, 1, 0)',
  ],
);

// 72:5712
final _q10 = ExamQuestion(
  id: 'q10',
  text: 'What occurs if an unhandled rejection happens in an async function when using await without a '
      'try...catch block in modern browser environments?',
  type: QuestionType.mcq,
  points: 2,
  code: 'async function loadUserData(userId) {\n'
      '  const response = await fetch(`/api/users/\${userId}`);\n'
      '  const data = await response.json();\n'
      '  return data;\n'
      '}\n'
      '\n'
      "loadUserData('invalid-id'); // No .catch() attached",
  codeFileName: 'userDataLoader.js',
  options: const [
    'The browser halts all further JavaScript execution across all worker threads.',
    "A global 'unhandledrejection' event is triggered, and the promise remains in rejected state.",
    'The async function automatically returns null as a fallback value.',
    'The HTTP request is automatically retried three times by the fetch spec.',
  ],
);

// 70:2598
final _q25 = ExamQuestion(
  id: 'q25',
  text: 'In CSS Grid Layout, which property setting allows items to repeat automatically across available '
      'viewport width without causing horizontal overflow?',
  type: QuestionType.mcq,
  points: 2,
  // exam_submit.exact §4.3 / §7: two lines.
  code: '.nexus-grid-container { display: grid;\n... }',
  options: const [
    '`grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));`',
    '`grid-template-columns: repeat(12, 1fr);`',
    '`grid-template-columns: repeat(auto-fill, 100vw);`',
    '`grid-auto-flow: column dense;`',
  ],
);

final _special = {1: _q1, 3: _q3, 9: _q9, 10: _q10, 25: _q25};

List<ExamQuestion> _questions() => [for (var i = 1; i <= 25; i++) _special[i] ?? _filler(i)];

/// The design's selected option per question; everything else → option one.
String _answerFor(int i) => switch (i) {
      1 => _q1.options[1],
      3 => _q3.options[2],
      9 => _q9.options[2],
      10 => _q10.options[1],
      25 => _q25.options[0],
      _ => 'Option one',
    };

/// Answers for questions [from]..[to] plus the shown question [current].
Map<String, dynamic> _answered(int count, {int? current}) => {
      for (var i = 1; i <= count; i++) 'q$i': _answerFor(i),
      if (current != null) 'q$current': _answerFor(current),
    };

Exam _exam({required Duration elapsed, required Map<String, dynamic> answers}) => Exam(
      id: _examId,
      title: 'Technical Assessment',
      durationMinutes: 45,
      passMark: 70,
      companyName: 'Tech Solutions',
      opportunityTitle: 'Frontend Development Intern',
      questions: _questions(),
      startedAt: _now.subtract(elapsed),
      savedAnswers: answers,
    );

Future<void> _setIndex(int index) async {
  final prefs = await SharedPreferences.getInstance();
  // Local exam state is keyed per user (fakeStudent id 'u1') and exam.
  await prefs.setString('opream.local.exam.u1.$_examId.index', '$index');
}

Future<void> _renderTake(
  WidgetTester tester, {
  required String name,
  required double height,
  required Exam Function() exam,
  int index = 0,
}) async {
  final overrides = await baseOverrides(user: fakeStudent());
  // The screen resumes at the locally remembered question index.
  if (index > 0) await _setIndex(index);
  await renderScreen(
    tester,
    ExamTakeScreen(examId: _examId, now: _clock),
    name: name,
    height: height,
    overrides: [...overrides, examProvider(_examId).overrideWith((ref) async => exam())],
  );
  // Dispose the screen so its countdown timer is cancelled.
  await tester.pumpWidget(const SizedBox.shrink());
}

Future<void> _pumpApp(
  WidgetTester tester,
  List overrides, {
  double width = 390,
  double height = 844,
  DateTime Function() now = _clock,
}) async {
  await loadAppFonts();
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(ProviderScope(
    overrides: [...overrides],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: ExamTakeScreen(examId: _examId, now: now),
    ),
  ));
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('exam_take canonical question (70:1830)', (tester) async {
    await _renderTake(
      tester,
      name: 'exam_take',
      height: 844,
      exam: () => _exam(elapsed: const Duration(seconds: 46), answers: _answered(2)),
    );
  });

  testWidgets('exam_take diagram variant (71:3218)', (tester) async {
    await _renderTake(
      tester,
      name: 'exam_take_diagram',
      index: 2,
      height: 943,
      exam: () => _exam(elapsed: const Duration(minutes: 9, seconds: 46), answers: _answered(7, current: 3)),
    );
  });

  testWidgets('exam_take selectors variant (72:5266)', (tester) async {
    await _renderTake(
      tester,
      name: 'exam_take_selectors',
      index: 8,
      height: 911,
      exam: () => _exam(elapsed: const Duration(minutes: 7, seconds: 46), answers: _answered(6, current: 9)),
    );
  });

  testWidgets('exam_take code-block variant (72:5712)', (tester) async {
    await _renderTake(
      tester,
      name: 'exam_take_code',
      index: 9,
      height: 1005,
      exam: () => _exam(elapsed: const Duration(minutes: 7, seconds: 46), answers: _answered(6, current: 10)),
    );
  });

  testWidgets('exam_take submit state (70:2598)', (tester) async {
    await _renderTake(
      tester,
      name: 'exam_take_submit',
      index: 24,
      height: 973,
      exam: () => _exam(elapsed: const Duration(minutes: 35, seconds: 15), answers: _answered(25)),
    );
  });

  testWidgets('exam_result screen', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(
      tester,
      const ExamResultScreen(examId: _examId),
      name: 'exam_result',
      height: 844,
      overrides: [
        ...overrides,
        examResultProvider(_examId).overrideWith(
          (ref) async => ExamResult(score: 17, maxScore: 20, percentage: 85, passed: true, status: 'graded'),
        ),
        examProvider(_examId).overrideWith(
          (ref) async => _exam(elapsed: Duration.zero, answers: const {}),
        ),
      ],
    );
  });

  // Narrow phones: every variant lays out at 320 px without overflow.
  testWidgets('exam_take variants fit 320 px', (tester) async {
    for (final index in [0, 2, 8, 9, 24]) {
      final overrides = await baseOverrides(user: fakeStudent());
      if (index > 0) await _setIndex(index);
      await _pumpApp(tester, [
        ...overrides,
        examProvider(_examId).overrideWith(
          (ref) async => _exam(elapsed: const Duration(minutes: 5), answers: _answered(3, current: index + 1)),
        ),
      ], width: 320, height: 640);
      expect(tester.takeException(), isNull, reason: 'question index $index');
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  // Narrow phones: the urgent timer pill (≤ 10 min left) and the blocking
  // time-up overlay also lay out at 320 px without overflow.
  testWidgets('exam_take urgent timer and time-up overlay fit 320 px', (tester) async {
    for (final index in [0, 24]) {
      final overrides = await baseOverrides(user: fakeStudent());
      if (index > 0) await _setIndex(index);
      await _pumpApp(tester, [
        ...overrides,
        examProvider(_examId).overrideWith(
          (ref) async =>
              _exam(elapsed: const Duration(minutes: 35, seconds: 15), answers: _answered(3, current: index + 1)),
        ),
      ], width: 320, height: 640);
      expect(find.text('09:45'), findsOneWidget, reason: 'urgent pill, question index $index');
      expect(tester.takeException(), isNull, reason: 'urgent pill, question index $index');
      await tester.pumpWidget(const SizedBox.shrink());
    }

    final overrides = await baseOverrides(user: fakeStudent());
    await _pumpApp(tester, [
      ...overrides,
      examsRepositoryProvider.overrideWithValue(_FailingSubmitRepo()),
      examProvider(_examId).overrideWith(
        (ref) async => _exam(elapsed: const Duration(minutes: 46), answers: _answered(3)),
      ),
    ], width: 320, height: 640);
    await tester.pump();
    expect(find.text('Submitting…'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'overlay submitting');
    for (final s in [2, 4, 8]) {
      await tester.pump(Duration(seconds: s));
      await tester.pump();
    }
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'overlay failed');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  // A manual submit is still in flight when the timer reaches 00:00 and then
  // fails: the time-up overlay must take over with automatic retries and end
  // on Retry / Exit, never on a spinner with no way out.
  testWidgets('exam_take manual submit overtaken by time-up ends on retry', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await _setIndex(24);
    final repo = _FailingSubmitRepo(holdFirst: true);
    var clock = _now;
    await _pumpApp(tester, [
      ...overrides,
      examsRepositoryProvider.overrideWithValue(repo),
      examProvider(_examId).overrideWith(
        (ref) async => _exam(elapsed: const Duration(minutes: 44, seconds: 57), answers: _answered(25)),
      ),
    ], now: () => clock);
    expect(find.text('00:03'), findsOneWidget);

    await tester.tap(find.text('Submit Exam (25/25)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400)); // dialog animation
    await tester.tap(find.text('Submit'));
    await tester.pump();
    expect(repo.submits, 1);

    // The deadline passes while the manual request is running.
    clock = _now.add(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Submitting…'), findsOneWidget);
    expect(repo.submits, 1, reason: 'the tick must not start a second request');

    // The manual request fails → automatic backoff (2/4/8 s), then Retry.
    repo.held.complete();
    await tester.pump();
    await tester.pump();
    expect(find.text('Submitting…'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    for (final s in [2, 4, 8]) {
      await tester.pump(Duration(seconds: s));
      await tester.pump();
    }
    expect(repo.submits, 4);
    expect(find.text('Submission failed'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Exit and retry later'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  // Interaction smoke test (no golden): select, flag, navigate. The screen is
  // disposed before the autosave debounce fires, so no request is made.
  testWidgets('exam_take interactions', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await _pumpApp(tester, [
      ...overrides,
      examProvider(_examId).overrideWith((ref) async => _exam(elapsed: Duration.zero, answers: const {})),
    ]);
    expect(find.text('45:00'), findsOneWidget);
    expect(find.text('0% Complete'), findsOneWidget);
    await tester.tap(find.text('Return a cleanup function inside the hook.'));
    await tester.pump();
    expect(find.text('4% Complete'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Flag question for review'));
    await tester.pump();
    expect(find.bySemanticsLabel('Unflag question'), findsOneWidget);
    await tester.tap(find.text('Next Question'));
    await tester.pump();
    expect(find.text('Question 2 of 25'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  // Time is up and the auto submit keeps failing: a blocking "Submitting…"
  // overlay covers the exam through 3 backoff retries (2/4/8 s), then turns
  // into "Submission failed" with Retry.
  testWidgets('exam_take auto submit failure blocks with retry', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    final repo = _FailingSubmitRepo();
    await _pumpApp(tester, [
      ...overrides,
      examsRepositoryProvider.overrideWithValue(repo),
      examProvider(_examId).overrideWith(
        (ref) async => _exam(elapsed: const Duration(minutes: 46), answers: const {}),
      ),
    ]);
    await tester.pump();
    expect(repo.submits, 1);
    expect(find.text('Submitting…'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    // The overlay blocks the exam underneath.
    await tester.tap(find.text('Next Question'), warnIfMissed: false);
    await tester.pump();
    expect(find.text('Question 1 of 25'), findsOneWidget);

    for (final s in [2, 4, 8]) {
      await tester.pump(Duration(seconds: s));
      await tester.pump();
      if (s < 8) expect(find.text('Submitting…'), findsOneWidget);
    }
    expect(repo.submits, 4);
    expect(find.text('Submission failed'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/exam_take_timeup_failed.png'));

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    expect(repo.submits, 5);
    expect(find.text('Submission failed'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  // A transient failure: the second automatic attempt succeeds and the
  // screen moves on to the result route (no retry UI left behind).
  testWidgets('exam_take auto submit recovers on backoff retry', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    final repo = _FailingSubmitRepo(failures: 1);
    await loadAppFonts();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      initialLocation: Routes.examTake(_examId),
      routes: [
        GoRoute(
          path: Routes.examTake(_examId),
          builder: (_, _) => ExamTakeScreen(examId: _examId, now: _clock),
        ),
        GoRoute(
          path: Routes.examResult(_examId),
          builder: (_, _) => const Scaffold(body: Text('RESULT')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        ...overrides,
        examsRepositoryProvider.overrideWithValue(repo),
        examProvider(_examId).overrideWith(
          (ref) async => _exam(elapsed: const Duration(minutes: 46), answers: const {}),
        ),
      ],
      child: MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
    ));
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(repo.submits, 1);
    expect(find.text('Submitting…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(repo.submits, 2);
    await tester.pumpAndSettle();
    expect(find.text('RESULT'), findsOneWidget);
    expect(find.text('Submission failed'), findsNothing);
  });
}

/// Exams repository whose submit fails [failures] times (default: always).
class _FailingSubmitRepo implements ExamsRepository {
  _FailingSubmitRepo({this.failures = 1 << 30, this.holdFirst = false});
  final int failures;

  /// The first submit waits for [held] before it resolves (or fails).
  final bool holdFirst;
  final held = Completer<void>();
  int submits = 0;

  @override
  Future<void> submitExam(String examId, Map<String, dynamic> answers) async {
    final n = ++submits;
    if (holdFirst && n == 1) await held.future;
    if (n <= failures) throw Exception('offline');
  }

  @override
  Future<void> autosaveAnswers(String examId, Map<String, dynamic> answers) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
