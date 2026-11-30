import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../auth/presentation/providers/auth_controller.dart';
import '../../../../../shared/widgets/app_avatar.dart';
import '../../../../../shared/widgets/figma_icon.dart';
import 'exam_take_style.dart';

/// Exam header (Figma 70:1831 / 70:2599): back + "Exam Details" + avatar.
class ExamTakeHeader extends ConsumerWidget {
  const ExamTakeHeader({
    super.key,
    required this.onBack,
    this.title = 'Exam Details',
  });

  final VoidCallback onBack;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return DecoratedBox(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            offset: Offset(0, 1),
            blurRadius: 8,
          ),
        ],
      ),
      child: ClipRect(
        child: BackdropFilter(
          // Figma BACKGROUND_BLUR radius 48 → σ 24.
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 64,
            color: ExamTokens.header,
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
            child: Row(
              children: [
                SizedBox(
                  width: 40,
                  height: 44,
                  child: OverflowBox(
                    maxWidth: 44,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Semantics(
                      button: true,
                      label: 'Back',
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onBack,
                          child: const SizedBox(
                            width: 44,
                            height: 44,
                            child: Center(
                              child: FigmaIcon(
                                '$examQuestionAsset/back_arrow.svg',
                                width: 16,
                                height: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: examInter(
                      14,
                      FontWeight.w600,
                      ExamTokens.text,
                      height: 17.5,
                    ),
                  ),
                ),
                SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: AppAvatar(
                      url: user?.avatarUrl,
                      initials: user?.initials ?? '',
                      size: 32,
                      placeholderAsset: '$examQuestionAsset/profile_avatar.png',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
