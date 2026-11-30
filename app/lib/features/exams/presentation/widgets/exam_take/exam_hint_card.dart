import 'package:flutter/material.dart';

import '../../../../../shared/widgets/figma_icon.dart';
import 'exam_take_style.dart';

/// 70:2275 "Micro Visual Aid" — hint card.
class ExamHintCard extends StatelessWidget {
  const ExamHintCard({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: ExamTokens.surfaceLow,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ExamTokens.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const FigmaIcon(
            '$examQuestionAsset/hint_code.svg',
            width: 15,
            height: 15,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: 19.5),
            child: Text(
              text,
              style: examInter(
                13,
                FontWeight.w400,
                ExamTokens.textSecondary,
                height: 18,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
