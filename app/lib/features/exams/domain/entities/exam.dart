enum QuestionType { mcq, multi, trueFalse, shortAnswer }

class ExamQuestion {
  ExamQuestion({
    required this.id,
    required this.text,
    required this.type,
    this.options = const [],
    this.points = 1,
    this.code,
    this.codeLanguage,
    this.codeFileName,
    this.hint,
    this.imageUrl,
    this.section,
    this.explanation,
  });

  final String id;
  final String text;
  final QuestionType type;

  /// Answer rationale, if the backend sends one. Never shown during an exam
  /// (it may equal [hint], which also falls back to `explanation`).
  final String? explanation;
  final List<String> options;
  final num points;

  /// Optional code snippet rendered in a code block.
  final String? code;
  final String? codeLanguage;
  final String? codeFileName;
  final String? hint;
  final String? imageUrl;
  final String? section;

  String get typeLabel => switch (type) {
    QuestionType.mcq => 'Single Choice',
    QuestionType.multi => 'Multiple Choice',
    QuestionType.trueFalse => 'True / False',
    QuestionType.shortAnswer => 'Short Answer',
  };

  static QuestionType parseType(String t) {
    final s = t.toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
    if (s.contains('short') || s.contains('text') || s.contains('essay'))
      return QuestionType.shortAnswer;
    if (s.contains('true') || s == 'tf' || s.contains('bool'))
      return QuestionType.trueFalse;
    if (s.contains('multi') || s.contains('checkbox') || s == 'msq')
      return QuestionType.multi;
    return QuestionType.mcq;
  }
}

class Exam {
  Exam({
    required this.id,
    required this.title,
    this.durationMinutes = 45,
    this.passMark,
    this.totalPoints,
    this.questions = const [],
    this.opportunityTitle = '',
    this.companyName = '',
    this.status = '',
    this.startsAt,
    this.endsAt,
    this.startedAt,
    this.savedAnswers = const {},
    this.submitted = false,
    this.stageLabel,
    this.sectionDescriptions = const {},
  });

  final String id;
  final String title;
  final int durationMinutes;
  final num? passMark;
  final num? totalPoints;
  final List<ExamQuestion> questions;
  final String opportunityTitle;
  final String companyName;
  final String status;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final DateTime? startedAt;

  /// questionId -> answer (option text or free text).
  final Map<String, dynamic> savedAnswers;
  final bool submitted;
  final String? stageLabel;

  /// Optional per-section descriptions from the payload's `sections[]`
  /// array, keyed by the lower-cased section title.
  final Map<String, String> sectionDescriptions;

  num get computedTotalPoints =>
      totalPoints ?? questions.fold<num>(0, (sum, q) => sum + q.points);

  /// Groups questions by section for the syllabus breakdown.
  Map<String, List<ExamQuestion>> get sections {
    final out = <String, List<ExamQuestion>>{};
    for (final q in questions) {
      out.putIfAbsent(q.section ?? q.typeLabel, () => []).add(q);
    }
    return out;
  }
}
