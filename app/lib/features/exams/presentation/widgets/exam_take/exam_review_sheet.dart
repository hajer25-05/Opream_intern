import 'package:flutter/material.dart';

import '../../../../../shared/widgets/figma_icon.dart';
import 'exam_take_style.dart';

/// "Review All Sections" sheet: question grid (answered / unanswered /
/// flagged); pops with the tapped question index.
class ExamReviewSheet extends StatelessWidget {
  const ExamReviewSheet({
    super.key,
    required this.current,
    required this.answered,
    required this.flagged,
  });

  final int current;
  final List<bool> answered;
  final List<bool> flagged;

  @override
  Widget build(BuildContext context) {
    final total = answered.length;
    final answeredCount = answered.where((a) => a).length;
    final flaggedCount = flagged.where((f) => f).length;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.8;

    Widget legend(Color bg, String label, {Color? border}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(4),
            border: border == null
                ? null
                : Border.all(color: border, width: 1.5),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: examInter(
            12,
            FontWeight.w500,
            ExamTokens.textSecondary,
            height: 16,
          ),
        ),
      ],
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ExamTokens.surfaceHigh,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Review All Sections',
                style: examInter(
                  16,
                  FontWeight.w600,
                  ExamTokens.text,
                  height: 22,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$answeredCount of $total answered • $flaggedCount flagged',
                style: examInter(
                  12,
                  FontWeight.w500,
                  ExamTokens.textSecondary,
                  height: 16,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  legend(ExamTokens.primary, 'Answered'),
                  legend(
                    ExamTokens.surfaceLow,
                    'Unanswered',
                    border: ExamTokens.surfaceHigh,
                  ),
                  legend(
                    ExamTokens.errorContainer,
                    'Flagged',
                    border: ExamTokens.error,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  itemCount: total,
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 56,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemBuilder: (context, i) {
                    final isAnswered = answered[i];
                    final isFlagged = flagged[i];
                    final isCurrent = i == current;
                    final bg = isFlagged
                        ? ExamTokens.errorContainer
                        : isAnswered
                        ? ExamTokens.primary
                        : ExamTokens.surfaceLow;
                    final fg = isFlagged
                        ? ExamTokens.error
                        : isAnswered
                        ? ExamTokens.onPrimary
                        : ExamTokens.textSecondary;
                    return Semantics(
                      button: true,
                      label:
                          'Question ${i + 1}, ${isAnswered ? 'answered' : 'unanswered'}'
                          '${isFlagged ? ', flagged' : ''}',
                      child: Material(
                        color: bg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: isCurrent
                              ? const BorderSide(
                                  color: ExamTokens.primaryBright,
                                  width: 2,
                                )
                              : BorderSide.none,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => Navigator.pop(context, i),
                          child: Stack(
                            children: [
                              Center(
                                child: Text(
                                  '${i + 1}',
                                  style: examInter(
                                    14,
                                    FontWeight.w600,
                                    fg,
                                    height: 20,
                                  ),
                                ),
                              ),
                              if (isFlagged)
                                const PositionedDirectional(
                                  top: 4,
                                  end: 4,
                                  child: FigmaIcon(
                                    '$examQuestionAsset/flag.svg',
                                    width: 8.8,
                                    height: 10,
                                    color: ExamTokens.error,
                                  ),
                                ),
                              if (isFlagged && isAnswered)
                                const PositionedDirectional(
                                  bottom: 4,
                                  end: 4,
                                  child: Icon(
                                    Icons.check,
                                    size: 10,
                                    color: ExamTokens.error,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
