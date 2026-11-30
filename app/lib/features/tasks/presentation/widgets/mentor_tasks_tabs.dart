import 'package:flutter/material.dart';

import 'mentor_tasks_common.dart';

class MentorTasksTabs extends StatelessWidget {
  const MentorTasksTabs({
    super.key,
    required this.selected,
    required this.counts,
    required this.onSelect,
  });

  final TasksTab selected;
  final Map<TasksTab, int>? counts;
  final ValueChanged<TasksTab> onSelect;

  static const _labels = {
    TasksTab.pending: 'Pending Review',
    TasksTab.assigned: 'Assigned',
    TasksTab.approved: 'Approved',
  };

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    // Natural chip widths with gap 4. On narrow screens the row scrolls
    // sideways instead of shrinking the text.
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    clipBehavior: Clip.none,
    child: Row(
      children: [
        for (final t in TasksTab.values) ...[
          if (t != TasksTab.pending) const SizedBox(width: 4),
          _chip(t),
        ],
      ],
    ),
  );

  Widget _chip(TasksTab t) {
    final on = t == selected;
    final c = counts?[t];
    return Semantics(
      selected: on,
      button: true,
      child: GestureDetector(
        onTap: () => onSelect(t),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: on ? mtPrimaryBright : mtSurfaceHigh,
            borderRadius: BorderRadius.circular(999),
            boxShadow: on ? mtCardShadow : null,
          ),
          child: Text(
            c == null ? _labels[t]! : '${_labels[t]} ($c)',
            maxLines: 1,
            style: mtText(
              12,
              FontWeight.w600,
              on ? Colors.white : mtOnSurfaceVariant,
              lh: 16,
            ),
          ),
        ),
      ),
    );
  }
}
