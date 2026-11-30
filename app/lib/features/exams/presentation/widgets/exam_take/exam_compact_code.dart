import 'package:flutter/material.dart';

import 'exam_code_support.dart';
import 'exam_take_style.dart';

/// 70:1880 — dark block, uppercase filename + 3 dots, no line numbers.
class ExamCompactCode extends StatelessWidget {
  const ExamCompactCode({super.key, required this.lines, this.fileName, this.language});
  final List<String> lines;
  final String? fileName;
  final String? language;

  @override
  Widget build(BuildContext context) {
    final style = examMono(13, ExamTokens.codeText, height: 21.13);
    final name = (fileName ?? '').trim().isNotEmpty ? fileName!.trim() : defaultCodeFileName(language);
    final body = lines.join('\n');
    return Semantics(
      label: 'Code snippet $name. Long press to copy.',
      child: GestureDetector(
        onLongPress: () => copyExamText(context, body),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: ExamTokens.codeBg, borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: examMono(11, const Color(0x99F0F1F2), height: 14, ls: 0.55),
                      ),
                    ),
                    const SizedBox(width: 8),
                    codeDot(8, const Color(0xB3BA1A1A)),
                    const SizedBox(width: 6),
                    codeDot(8, const Color(0xB34EDEA3)),
                    const SizedBox(width: 6),
                    codeDot(8, const Color(0xB3DAE1FF)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Text.rich(
                  TextSpan(children: [
                    for (var i = 0; i < lines.length; i++) ...[
                      if (i > 0) const TextSpan(text: '\n'),
                      highlightCodeLine(lines[i], compactCodePalette),
                    ],
                  ]),
                  style: style,
                  softWrap: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
