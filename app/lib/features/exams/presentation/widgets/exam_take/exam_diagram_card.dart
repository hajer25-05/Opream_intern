import 'package:flutter/material.dart';

import '../../../../../shared/widgets/figma_icon.dart';
import 'exam_take_style.dart';

/// 71:3542 — diagram card: illustration (question media) + caption.
class ExamDiagramCard extends StatelessWidget {
  const ExamDiagramCard({
    super.key,
    required this.url,
    this.caption,
    this.title,
    this.formula,
  });

  final String url;
  final String? caption;

  /// Header row (71:3543): ruler icon + title on the start side, formula on
  /// the end side. Hidden when [title] is null.
  final String? title;
  final String? formula;

  Widget _header() => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 28),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 10.22),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const FigmaIcon(
                    '$examQuestionAsset/diagram_ruler.svg',
                    width: 13.33,
                    height: 13.33,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      title!,
                      style: examInter(
                        11,
                        FontWeight.w600,
                        ExamTokens.textMuted,
                        height: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // The formula hugs its text (capped) so the title gets the rest.
          if (formula != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Text(
                formula!,
                style: examMono(
                  11,
                  ExamTokens.primary,
                  height: 14,
                  weight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    Widget broken(BuildContext _, Object _, StackTrace? _) => const SizedBox(
      height: 120,
      child: Center(
        child: Icon(Icons.broken_image_outlined, color: ExamTokens.outline),
      ),
    );
    final image = url.startsWith('assets/')
        ? Image.asset(
            url,
            width: double.infinity,
            fit: BoxFit.contain,
            errorBuilder: broken,
          )
        : Image.network(
            url,
            width: double.infinity,
            fit: BoxFit.contain,
            errorBuilder: broken,
            loadingBuilder: (_, child, progress) => progress == null
                ? child
                : const SizedBox(
                    height: 120,
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: ExamTokens.primary,
                      ),
                    ),
                  ),
          );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ExamTokens.surfaceLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          if (title != null) _header(),
          Semantics(
            image: true,
            label: caption ?? 'Question illustration',
            child: image,
          ),
          if (caption != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(6.75, 8, 6.75, 0),
              child: Text(
                caption!,
                textAlign: TextAlign.center,
                style: examInter(
                  11,
                  FontWeight.w500,
                  ExamTokens.textMuted,
                  height: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
