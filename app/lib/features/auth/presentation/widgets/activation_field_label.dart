import 'package:flutter/material.dart';

const _kTextSecondary = Color(0xFF5B5454);

class ActivationFieldLabel extends StatelessWidget {
  const ActivationFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(fontSize: 16, color: _kTextSecondary));
}
