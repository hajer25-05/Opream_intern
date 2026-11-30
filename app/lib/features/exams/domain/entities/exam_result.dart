class ExamResult {
  ExamResult({
    this.score,
    this.maxScore,
    this.percentage,
    this.passed,
    this.status = '',
    this.pendingManual = false,
  });

  final num? score;
  final num? maxScore;
  final num? percentage;
  final bool? passed;
  final String status;
  final bool pendingManual;
}
