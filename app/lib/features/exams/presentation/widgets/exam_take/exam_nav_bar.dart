import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../../../shared/widgets/figma_icon.dart';
import 'exam_flag_button.dart';
import 'exam_take_style.dart';

/// 70:2014 — floating sticky action bar (blurred, translucent).
class ExamNavBar extends StatelessWidget {
  const ExamNavBar({
    super.key,
    required this.canGoBack,
    required this.flagged,
    required this.enabled,
    required this.onPrevious,
    required this.onFlag,
    required this.onNext,
  });

  final bool canGoBack;
  final bool flagged;
  final bool enabled;
  final VoidCallback onPrevious;
  final VoidCallback onFlag;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    final radius = BorderRadius.circular(12);
    final back = canGoBack && enabled;
    // Narrow phones (< 340 px): tighter button padding so "Next Question"
    // fits; the label also scales down rather than truncating.
    final compact = MediaQuery.sizeOf(context).width < 340;
    return DecoratedBox(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Color(0x0F000000),
            offset: Offset(0, -4),
            blurRadius: 16,
          ),
        ],
      ),
      child: ClipRect(
        child: BackdropFilter(
          // BACKGROUND_BLUR radius 24 → σ 12.
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            color: const Color(0xF2FFFFFF),
            padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + inset),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 512),
                child: Row(
                  children: [
                    // 70:1830 draws Previous at full strength on question 1;
                    // there it is simply a no-op.
                    Semantics(
                      button: true,
                      enabled: back,
                      child: Material(
                        color: ExamTokens.surfaceMid,
                        borderRadius: radius,
                        child: InkWell(
                          borderRadius: radius,
                          onTap: back ? onPrevious : null,
                          child: Container(
                            height: 48,
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 8 : 12,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const FigmaIcon(
                                  '$examQuestionAsset/chevron_left.svg',
                                  width: 6.17,
                                  height: 10,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Previous',
                                  style: examInter(
                                    14,
                                    FontWeight.w600,
                                    ExamTokens.text,
                                    height: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ExamFlagButton(
                      flagged: flagged,
                      onTap: onFlag,
                      enabled: enabled,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: radius,
                          boxShadow: examButtonShadow,
                        ),
                        child: Material(
                          color: ExamTokens.primary,
                          borderRadius: radius,
                          child: InkWell(
                            borderRadius: radius,
                            onTap: enabled ? onNext : null,
                            child: Container(
                              height: 48,
                              padding: EdgeInsets.symmetric(
                                horizontal: compact ? 10 : 16,
                              ),
                              alignment: Alignment.center,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Next Question',
                                      maxLines: 1,
                                      style: examInter(
                                        14,
                                        FontWeight.w600,
                                        ExamTokens.onPrimary,
                                        height: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const FigmaIcon(
                                      '$examQuestionAsset/chevron_right.svg',
                                      width: 6.17,
                                      height: 10,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
