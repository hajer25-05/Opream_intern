/// In-progress exam state mirrored on the device (per user and exam), so a
/// failed autosave, the current question, flags and a locally started timer
/// survive leaving the screen.
class ExamDraft {
  const ExamDraft({
    this.answers,
    this.flags = const [],
    this.index,
    this.startedAt,
  });

  /// questionId -> answer; null when nothing is stored.
  final Map<String, dynamic>? answers;
  final List<String> flags;
  final int? index;
  final DateTime? startedAt;

  /// Draft id for one user's attempt at one exam.
  static String idFor(String userId, String examId) => '$userId.$examId';
}
