import '../../../../core/network/json.dart';
import '../../domain/entities/exam.dart';
import '../../domain/entities/exam_result.dart';

ExamQuestion examQuestionFromJson(Json j, int index) {
  final type = ExamQuestion.parseType(
    J.str(j, ['type', 'questionType'], 'MCQ'),
  );
  var options = J.strings(j, ['options', 'choices', 'answers']);
  if (options.isEmpty && type == QuestionType.trueFalse)
    options = const ['True', 'False'];
  return ExamQuestion(
    id: J.str(j, ['id', '_id', 'questionId'], 'q$index'),
    text: J.str(j, ['questionText', 'text', 'question', 'prompt', 'title']),
    type: type,
    options: options,
    points: J.number(j, ['points', 'score', 'marks'], 1),
    code: J.strOrNull(j, ['code', 'codeSnippet', 'snippet']),
    codeLanguage: J.strOrNull(j, ['codeLanguage', 'language']),
    codeFileName: J.strOrNull(j, ['codeFileName', 'fileName']),
    hint: J.strOrNull(j, ['hint', 'note', 'explanation']),
    imageUrl: J.strOrNull(j, ['imageUrl', 'image']),
    section: J.strOrNull(j, ['section', 'subject', 'category']),
    explanation: J.strOrNull(j, ['explanation', 'rationale']),
  );
}

/// Optional `sections[]` array (top level or inside `exam`): lower-cased
/// section title -> description (or summary).
Map<String, String> _sectionDescriptions(Json json) {
  final out = <String, String>{};
  final rawSections =
      json['sections'] ??
      (json['exam'] is Map ? (json['exam'] as Map)['sections'] : null);
  if (rawSections is List) {
    for (final s in rawSections.whereType<Map>()) {
      final name = (s['title'] ?? s['name'] ?? '')
          .toString()
          .trim()
          .toLowerCase();
      if (name.isNotEmpty)
        out[name] = (s['description'] ?? s['summary'])?.toString().trim() ?? '';
    }
  }
  return out;
}

Exam examFromJson(Json json) {
  final j = J.child(json, ['exam']) ?? json;
  final opp = J.child(j, ['opportunity', 'opportunityId']);
  final submission = J.child(json, ['submission', 'mySubmission', 'attempt']);
  final questions = J.children(j, ['questions', 'items']);
  final answers = <String, dynamic>{};
  final rawAnswers =
      J.pick(submission, ['answers']) ??
      J.pick(json, ['answers', 'savedAnswers']);
  if (rawAnswers is Map) {
    rawAnswers.forEach((k, v) => answers[k.toString()] = v);
  } else if (rawAnswers is List) {
    for (final a in rawAnswers.whereType<Map>()) {
      final m = J.asJson(a);
      final qid = J.str(m, ['questionId', 'question', 'id']);
      if (qid.isNotEmpty)
        answers[qid] = J.pick(m, ['answer', 'value', 'selected']);
    }
  }
  final submissionStatus = J.str(submission, ['status']).toLowerCase();
  return Exam(
    id: J.id(j, ['examId']),
    title: J.str(j, ['title', 'name'], 'Assessment'),
    durationMinutes: J.integer(j, [
      'durationMinutes',
      'duration',
      'timeLimit',
    ], 45),
    passMark: J.numberOrNull(j, [
      'passMark',
      'passingScore',
      'passPercentage',
      'passScore',
    ]),
    totalPoints: J.numberOrNull(j, ['totalPoints', 'totalScore', 'maxScore']),
    questions: [
      for (var i = 0; i < questions.length; i++)
        examQuestionFromJson(questions[i], i),
    ],
    opportunityTitle: J.str(opp, ['title']),
    companyName: J.str(opp, ['company.name', 'companyName']),
    status: J.str(j, ['status']),
    startsAt: J.date(j, [
      'startsAt',
      'availableFrom',
      'windowStart',
      'opensAt',
    ]),
    endsAt: J.date(j, [
      'endsAt',
      'availableUntil',
      'windowEnd',
      'closesAt',
      'deadline',
    ]),
    startedAt: J.date(submission, ['startedAt', 'createdAt']),
    savedAnswers: answers,
    submitted:
        submissionStatus.contains('submit') ||
        submissionStatus.contains('grad') ||
        J.boolean(json, ['submitted']),
    stageLabel: J.strOrNull(j, ['stage', 'stageLabel']),
    sectionDescriptions: _sectionDescriptions(json),
  );
}

ExamResult examResultFromJson(Json json) {
  final j = J.child(json, ['result', 'submission']) ?? json;
  final p = J.pick(j, ['passed', 'isPassed']);
  return ExamResult(
    score: J.numberOrNull(j, ['score', 'totalScore', 'autoScore']),
    maxScore: J.numberOrNull(j, ['maxScore', 'totalPoints', 'outOf']),
    percentage: J.numberOrNull(j, ['percentage', 'percent']),
    passed: p is bool ? p : null,
    status: J.str(j, ['status']),
    pendingManual: J.boolean(j, [
      'pendingManualGrading',
      'pendingGrading',
      'needsGrading',
    ]),
  );
}
