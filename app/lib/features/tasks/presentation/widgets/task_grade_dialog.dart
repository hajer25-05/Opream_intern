import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'mentor_tasks_common.dart';

class TaskGradeDialog extends StatefulWidget {
  const TaskGradeDialog({
    super.key,
    required this.maxScore,
    required this.studentName,
  });

  final num maxScore;
  final String studentName;

  @override
  State<TaskGradeDialog> createState() => _GradeDialogState();
}

class _GradeDialogState extends State<TaskGradeDialog> {
  final _score = TextEditingController();
  final _feedback = TextEditingController();

  @override
  void dispose() {
    _score.dispose();
    _feedback.dispose();
    super.dispose();
  }

  num? get _value {
    final v = num.tryParse(_score.text.trim());
    if (v == null || v < 0 || v > widget.maxScore) return null;
    return v;
  }

  @override
  Widget build(BuildContext context) {
    final invalid = _score.text.trim().isNotEmpty && _value == null;
    return AlertDialog(
      title: Text(
        'Approve & Grade',
        style: mtText(18, FontWeight.w600, mtOnSurface),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.studentName,
              style: mtText(13, FontWeight.w400, mtOnSurfaceVariant, lh: 18),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _score,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Score',
                suffixText: '/ ${mtNum(widget.maxScore)}',
                errorText: invalid
                    ? 'Enter 0 – ${mtNum(widget.maxScore)}'
                    : null,
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _feedback,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Feedback',
                hintText: 'What went well, what to improve…',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: mtPrimary),
          onPressed: _value == null
              ? null
              : () => Navigator.pop(context, (_value!, _feedback.text.trim())),
          child: const Text('Approve'),
        ),
      ],
    );
  }
}
