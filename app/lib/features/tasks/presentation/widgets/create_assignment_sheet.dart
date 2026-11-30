import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../placements/domain/entities/placement.dart';
import '../../../placements/presentation/providers/placements_providers.dart';
import '../../di/tasks_di.dart';
import '../providers/tasks_providers.dart';
import 'mentor_tasks_common.dart';

class CreateAssignmentSheet extends ConsumerStatefulWidget {
  const CreateAssignmentSheet({super.key});

  @override
  ConsumerState<CreateAssignmentSheet> createState() =>
      _CreateAssignmentSheetState();
}

class _CreateAssignmentSheetState extends ConsumerState<CreateAssignmentSheet> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _maxScore = TextEditingController(text: '100');
  final _weight = TextEditingController(text: '20');
  late DateTime _due;
  bool _all = true;
  final Set<String> _selected = {};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final now = mentorTasksNow().add(const Duration(days: 7));
    _due = DateTime(now.year, now.month, now.day, 23, 59);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _maxScore.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _due.isBefore(now) ? now : _due,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_due),
    );
    if (!mounted) return;
    setState(
      () => _due = DateTime(
        d.year,
        d.month,
        d.day,
        t?.hour ?? _due.hour,
        t?.minute ?? _due.minute,
      ),
    );
  }

  Future<void> _submit(List<Placement> placements) async {
    final targets = _all
        ? placements
        : placements.where((p) => _selected.contains(p.id)).toList();
    final maxScore = num.tryParse(_maxScore.text.trim());
    final weight = num.tryParse(_weight.text.trim());
    String? problem;
    if (_title.text.trim().isEmpty) {
      problem = 'Please enter a task title.';
    } else if (targets.isEmpty) {
      problem = 'Select at least one student.';
    } else if (maxScore == null || maxScore <= 0) {
      problem = 'Max score must be a positive number.';
    } else if (weight == null || weight < 0 || weight > 100) {
      problem = 'Weight must be between 0 and 100.';
    }
    if (problem != null) {
      showMessage(context, problem, error: true);
      return;
    }
    setState(() => _busy = true);
    final createTask = ref.read(createTaskProvider);
    var ok = 0;
    Object? lastError;
    // No bulk endpoint: one POST /api/placements/{id}/tasks per student.
    for (final p in targets) {
      try {
        await createTask(
          p.id,
          title: _title.text.trim(),
          description: _description.text.trim(),
          dueDate: _due,
          maxScore: maxScore!,
          weight: weight!,
        );
        ok++;
        ref.invalidate(placementTasksProvider(p.id));
      } catch (e) {
        lastError = e;
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok == 0) {
      showError(
        context,
        lastError ?? AppException('Could not create the task.'),
      );
      return;
    }
    if (ok < targets.length) {
      showMessage(
        context,
        'Assigned to $ok of ${targets.length} students',
        error: true,
      );
    }
    Navigator.pop(context, ok);
  }

  InputDecoration _dec(String label, {String? hint, String? suffix}) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
        suffixText: suffix,
        isDense: true,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final placementsAsync = ref.watch(mentorPlacementsProvider);
    final placements = placementsAsync.value ?? const <Placement>[];
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final n = _all ? placements.length : _selected.length;
    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TaskGrabber(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                'Create Assignment',
                style: mtText(18, FontWeight.w600, mtOnSurface, lh: 24),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Assign to',
                      style: mtText(13, FontWeight.w600, mtOnSurface, lh: 18),
                    ),
                    const SizedBox(height: 4),
                    AsyncView<List<Placement>>(
                      value: placementsAsync,
                      compact: true,
                      onRetry: () => ref.invalidate(mentorPlacementsProvider),
                      data: (list) => list.isEmpty
                          ? const EmptyState(
                              compact: true,
                              message: 'No students are assigned to you yet.',
                            )
                          : Container(
                              decoration: BoxDecoration(
                                color: mtSurfaceLow,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                children: [
                                  CheckboxListTile(
                                    dense: true,
                                    value: _all,
                                    activeColor: mtPrimary,
                                    title: Text(
                                      'All my students (${list.length})',
                                      style: mtText(
                                        14,
                                        FontWeight.w600,
                                        mtOnSurface,
                                      ),
                                    ),
                                    onChanged: (v) =>
                                        setState(() => _all = v ?? false),
                                  ),
                                  if (!_all)
                                    for (final p in list)
                                      CheckboxListTile(
                                        dense: true,
                                        value: _selected.contains(p.id),
                                        activeColor: mtPrimary,
                                        title: Text(
                                          p.student.name,
                                          style: mtText(
                                            14,
                                            FontWeight.w500,
                                            mtOnSurface,
                                          ),
                                        ),
                                        subtitle: p.companyName.isEmpty
                                            ? null
                                            : Text(
                                                p.companyName,
                                                style: mtText(
                                                  12,
                                                  FontWeight.w400,
                                                  mtOnSurfaceVariant,
                                                ),
                                              ),
                                        onChanged: (v) => setState(
                                          () => v == true
                                              ? _selected.add(p.id)
                                              : _selected.remove(p.id),
                                        ),
                                      ),
                                ],
                              ),
                            ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _title,
                      textInputAction: TextInputAction.next,
                      decoration: _dec(
                        'Title',
                        hint: 'e.g. Module 4: State Management',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _description,
                      minLines: 3,
                      maxLines: 6,
                      decoration: _dec(
                        'Description',
                        hint: 'Deliverables, rubric, links…',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Material(
                      color: mtSurfaceLow,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: _pickDue,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              const FigmaIcon(
                                '$kMtAssets/clock.svg',
                                width: 16,
                                height: 16,
                                color: mtPrimary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Due ${DateFormat('EEE, MMM d · h:mm a').format(_due)}',
                                  style: mtText(
                                    14,
                                    FontWeight.w500,
                                    mtOnSurface,
                                  ),
                                ),
                              ),
                              Text(
                                'Change',
                                style: mtText(
                                  13,
                                  FontWeight.w600,
                                  mtPrimaryBright,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _maxScore,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.]'),
                              ),
                            ],
                            decoration: _dec('Max score'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _weight,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.]'),
                              ),
                            ],
                            decoration: _dec('Weight', suffix: '%'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: TaskTap(
                  color: placements.isEmpty || _busy
                      ? mtPrimary.withValues(alpha: 0.5)
                      : mtPrimary,
                  height: 44,
                  shadow: true,
                  onTap: () {
                    if (_busy || placements.isEmpty) return;
                    _submit(placements);
                  },
                  child: Center(
                    child: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Assign to $n student${n == 1 ? '' : 's'}',
                            style: mtText(
                              14,
                              FontWeight.w600,
                              Colors.white,
                              lh: 20,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
