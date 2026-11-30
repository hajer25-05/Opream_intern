import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../shared/widgets/figma_icon.dart';
import 'exam_primary_button.dart';
import 'exam_take_style.dart';

/// 70:2867 / 70:2574 — Submit + Review All Sections (last question).
class ExamSubmitBar extends StatelessWidget {
  const ExamSubmitBar({
    super.key,
    required this.answered,
    required this.total,
    required this.submitting,
    required this.onSubmit,
    required this.onReview,
  });

  final int answered;
  final int total;
  final bool submitting;
  final VoidCallback? onSubmit;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    final radius = BorderRadius.circular(12);
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16, 17, 16, math.max(21, inset)),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 512),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExamPrimaryButton(
                label: 'Submit Exam ($answered/$total)',
                icon: const FigmaIcon(
                  '$examSubmitAsset/send.svg',
                  width: 15.83,
                  height: 13.33,
                ),
                loading: submitting,
                onPressed: onSubmit,
              ),
              const SizedBox(height: 17),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  boxShadow: examShadowSm,
                ),
                child: Material(
                  color: Colors.white,
                  borderRadius: radius,
                  child: InkWell(
                    borderRadius: radius,
                    onTap: onReview,
                    child: SizedBox(
                      height: 48,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const FigmaIcon(
                            '$examSubmitAsset/review_list.svg',
                            width: 15,
                            height: 13.33,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Review All Sections',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: examInter(
                                14,
                                FontWeight.w600,
                                ExamTokens.primary,
                                height: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
