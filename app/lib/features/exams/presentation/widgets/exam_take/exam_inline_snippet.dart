import 'package:flutter/material.dart';

import '../../../../../shared/widgets/figma_icon.dart';
import 'exam_code_support.dart';
import 'exam_take_style.dart';

/// One-line code (70:2803): light snippet with the `<>` glyph.
class ExamInlineSnippet extends StatelessWidget {
  const ExamInlineSnippet({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Code snippet. Long press to copy.',
    child: GestureDetector(
      onLongPress: () => copyExamText(context, code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: ExamTokens.surfaceMid,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const FigmaIcon(
              '$examSubmitAsset/code.svg',
              width: 13.33,
              height: 8,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 4.34),
                child: Text(
                  code,
                  style: examMono(12, ExamTokens.textSecondary, height: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
