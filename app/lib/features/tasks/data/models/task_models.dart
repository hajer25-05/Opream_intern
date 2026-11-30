import '../../../../core/network/json.dart';
import '../../../placements/data/models/placement_models.dart';
import '../../domain/entities/task_item.dart';
import '../../domain/entities/task_submission.dart';

TaskItem taskItemFromJson(Json j) => TaskItem(
  id: J.id(j, ['taskId']),
  title: J.str(j, ['title', 'name'], 'Task'),
  description: J.str(j, ['description', 'details']),
  dueDate: J.date(j, ['dueDate', 'deadline', 'dueAt']),
  maxScore: J.number(j, ['maxScore', 'points'], 100),
  weight: J.numberOrNull(j, ['weight']),
  placementId: J.ref(j, ['placementId', 'placement']),
  status: J.str(j, ['status']),
  allowLate: J.boolean(j, ['allowLateSubmission', 'allowLate']),
);

TaskSubmission taskSubmissionFromJson(
  Json j, {
  String? taskId,
  String? taskTitle,
}) {
  final task = J.child(j, ['task', 'taskId']);
  final company = J.name(j, [
    'company.name',
    'companyName',
    'placement.company.name',
  ]);
  return TaskSubmission(
    id: J.id(j, ['submissionId']),
    taskId:
        J.ref(task, ['id', '_id']) ??
        J.ref(j, ['taskId', 'task']) ??
        taskId ??
        '',
    taskTitle: J.str(task, [
      'title',
    ], taskTitle ?? J.str(j, ['taskTitle', 'title'])),
    student: studentRefFromAny(j),
    kind: J.str(j, ['kind', 'type'], 'link'),
    value: J.str(j, ['value', 'link', 'url', 'content', 'text', 'fileName']),
    submittedAt: J.date(j, ['submittedAt', 'createdAt']),
    status: J.str(j, ['status']),
    score: J.numberOrNull(j, ['score', 'grade']),
    feedback: J.strOrNull(j, ['feedback', 'comment']),
    companyName: company.isEmpty ? null : company,
  );
}
