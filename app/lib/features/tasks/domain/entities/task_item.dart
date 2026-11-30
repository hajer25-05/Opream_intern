/// A task (deliverable) assigned to one placement.
class TaskItem {
  TaskItem({
    required this.id,
    required this.title,
    this.description = '',
    this.dueDate,
    this.maxScore = 100,
    this.weight,
    this.placementId,
    this.status = '',
    this.allowLate = false,
  });

  final String id;
  final String title;
  final String description;
  final DateTime? dueDate;
  final num maxScore;
  final num? weight;
  final String? placementId;
  final String status;
  final bool allowLate;

  bool get isOverdue => dueDate != null && dueDate!.isBefore(DateTime.now());
}
