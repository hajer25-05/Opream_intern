import 'package:flutter/material.dart';

import '../../../../../shared/widgets/figma_icon.dart';
import 'exam_take_style.dart';

/// Flag-for-review toggle (outline flag → filled flag on a tinted tile).
class ExamFlagButton extends StatelessWidget {
  const ExamFlagButton({
    super.key,
    required this.flagged,
    required this.onTap,
    this.size = 48,
    this.enabled = true,
  });

  final bool flagged;
  final VoidCallback onTap;
  final double size;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size >= 48 ? 12 : 8);
    final scale = size / 48;
    return Semantics(
      button: true,
      toggled: flagged,
      label: flagged ? 'Unflag question' : 'Flag question for review',
      child: Material(
        color: flagged ? ExamTokens.primaryContainer : ExamTokens.surfaceMid,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: enabled ? onTap : null,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: FigmaIcon(
                '$examQuestionAsset/flag.svg',
                width: 13.75 * scale,
                height: 15.58 * scale,
                color: flagged ? ExamTokens.primaryBright : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
