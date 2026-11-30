import 'package:flutter/material.dart';

import '../../../../../shared/widgets/figma_icon.dart';
import 'exam_code_support.dart';
import 'exam_take_style.dart';

/// 72:5712 — terminal block: 30 px header strip (dots, filename, Copy),
/// line numbers, horizontal scroll.
class ExamTerminalCode extends StatelessWidget {
  const ExamTerminalCode({
    super.key,
    required this.lines,
    this.fileName,
    this.language,
  });

  final List<String> lines;
  final String? fileName;
  final String? language;

  @override
  Widget build(BuildContext context) {
    final style = examMono(12, ExamTokens.codeText, height: 19.5);
    final name = (fileName ?? '').trim().isNotEmpty
        ? fileName!.trim()
        : defaultCodeFileName(language);
    final body = lines.join('\n');
    const muted = Color(0x99F0F1F2);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ExamTokens.codeBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 30,
            color: const Color(0x4D000000),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                codeDot(10, const Color(0xCCBA1A1A)),
                const SizedBox(width: 6),
                codeDot(10, const Color(0xCCFACC15)),
                const SizedBox(width: 6),
                codeDot(10, const Color(0xCC4EDEA3)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: examMono(
                      11,
                      muted,
                      height: 14,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  label: 'Copy code',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(4),
                    onTap: () => copyExamText(context, body),
                    child: SizedBox(
                      height: 30,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const FigmaIcon(
                            '$examQuestionAsset/copy.svg',
                            width: 9.92,
                            height: 11.67,
                            color: muted,
                          ),
                          const SizedBox(width: 4),
                          ExcludeSemantics(
                            child: Text(
                              'Copy',
                              style: examInter(
                                11,
                                FontWeight.w500,
                                muted,
                                height: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  child: Text(
                    [for (var i = 1; i <= lines.length; i++) '$i'].join('\n'),
                    textAlign: TextAlign.end,
                    softWrap: false,
                    style: style.copyWith(color: const Color(0x66F0F1F2)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          for (var i = 0; i < lines.length; i++) ...[
                            if (i > 0) const TextSpan(text: '\n'),
                            highlightCodeLine(lines[i], terminalCodePalette),
                          ],
                        ],
                      ),
                      style: style,
                      softWrap: false,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
