import 'package:flutter/material.dart';

import 'student_details_tokens.dart';

enum StudentDetailsTab { overview, sessions, tasks, reports }

class StudentDetailsTabs extends StatelessWidget {
  const StudentDetailsTabs({
    super.key,
    required this.selected,
    required this.labels,
    required this.onSelect,
  });

  final StudentDetailsTab selected;
  final Map<StudentDetailsTab, String> labels;
  final ValueChanged<StudentDetailsTab> onSelect;

  @override
  Widget build(BuildContext context) => Container(
    height: 60,
    margin: const EdgeInsets.symmetric(horizontal: 16),
    padding: const EdgeInsets.all(4),
    decoration: const BoxDecoration(
      color: sdSurfaceHigh,
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
    child: Row(
      children: [
        for (final t in StudentDetailsTab.values) ...[
          if (t.index > 0) const SizedBox(width: 6),
          Expanded(
            child: Semantics(
              selected: t == selected,
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(t),
                child: Center(child: _tabLabel(t)),
              ),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _tabLabel(StudentDetailsTab t) {
    final label = labels[t]!;
    final isSel = t == selected;
    final text = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 2,
        softWrap: false,
        style: sdText(
          14,
          FontWeight.w600,
          isSel ? sdPrimary : sdSecondary,
          height: 20 / 14,
        ),
      ),
    );
    final twoLines = label.contains('\n');
    return Container(
      height: twoLines ? 52 : 32,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: isSel
          ? const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(8)),
              boxShadow: [sdCardShadow],
            )
          : null,
      child: text,
    );
  }
}
