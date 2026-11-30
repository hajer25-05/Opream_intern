import 'exam.dart';

/// Answer rules of an [ExamQuestion]: what a stored / restored answer means.
extension ExamQuestionAnswer on ExamQuestion {
  /// Maps a saved answer (option index, option text, list, free text) to the
  /// in-exam shape: option text for single choice, a list of option texts for
  /// multi, the text for short answers. Empty answers become `null`.
  dynamic normalizeAnswer(dynamic v) {
    if (v == null) return null;
    String option(dynamic x) {
      if (x is num && x.toInt() >= 0 && x.toInt() < options.length) {
        return options[x.toInt()];
      }
      return x.toString();
    }

    switch (type) {
      case QuestionType.multi:
        final list = v is List ? v.map(option).toList() : [option(v)];
        return list.isEmpty ? null : list;
      case QuestionType.shortAnswer:
        final s = v.toString();
        return s.trim().isEmpty ? null : s;
      case QuestionType.mcq:
      case QuestionType.trueFalse:
        return option(v);
    }
  }
}

/// Whether [answer] (in the normalized shape) counts as answered.
bool isExamAnswerGiven(dynamic answer) {
  if (answer is List) return answer.isNotEmpty;
  if (answer is String) return answer.trim().isNotEmpty;
  return answer != null;
}
