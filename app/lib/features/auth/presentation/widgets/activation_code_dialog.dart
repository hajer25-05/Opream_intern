import 'package:flutter/material.dart';

const _kPrimary = Color(0xFF1D4DA1);

/// "Paste the code or link from your email" prompt (returns the trimmed text).
class ActivationCodeDialog extends StatefulWidget {
  const ActivationCodeDialog({super.key, required this.title});

  final String title;

  @override
  State<ActivationCodeDialog> createState() => ActivationCodeDialogState();
}

class ActivationCodeDialogState extends State<ActivationCodeDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _done() {
    final v = _ctrl.text.trim();
    if (v.isNotEmpty) Navigator.pop(context, v);
  }

  @override
  Widget build(BuildContext context) {
    final empty = _ctrl.text.trim().isEmpty;
    return AlertDialog(
      title: Text(
        widget.title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        minLines: 1,
        maxLines: 3,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          hintText: 'Paste the code or link from your email',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _kPrimary),
          onPressed: empty ? null : _done,
          child: const Text('Use code'),
        ),
      ],
    );
  }
}
