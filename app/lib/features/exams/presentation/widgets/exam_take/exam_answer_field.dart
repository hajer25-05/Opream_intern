import 'package:flutter/material.dart';

import 'exam_take_style.dart';

class ExamAnswerField extends StatelessWidget {
  const ExamAnswerField({
    super.key,
    required this.controller,
    required this.enabled,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          enabled: enabled,
          onChanged: onChanged,
          minLines: 5,
          maxLines: 12,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          style: examInter(14, FontWeight.w400, ExamTokens.text, height: 20),
          decoration: InputDecoration(
            hintText: 'Type your answer here…',
            hintStyle: examInter(
              14,
              FontWeight.w400,
              ExamTokens.outline,
              height: 20,
            ),
            filled: true,
            fillColor: ExamTokens.surfaceLow,
            contentPadding: const EdgeInsets.all(16),
            border: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide.none,
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: const BorderSide(
                color: ExamTokens.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (_, v, _) => Text(
            '${v.text.trim().length} characters',
            textAlign: TextAlign.end,
            style: examInter(
              11,
              FontWeight.w500,
              ExamTokens.textSecondary,
              height: 16,
            ),
          ),
        ),
      ],
    );
  }
}
