import 'package:flutter/material.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/figma_icon.dart';
import 'exam_intro_tokens.dart';
import '../../../auth/domain/entities/app_user.dart';

class ExamIntroHeader extends StatelessWidget {
  const ExamIntroHeader({super.key, required this.user, required this.onBack});

  final AppUser? user;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF9FAFB), // #F8F9FA @ 85% over white
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            offset: Offset(0, 1),
            blurRadius: 8,
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                SizedBox(
                  width: 40,
                  height: 44,
                  child: OverflowBox(
                    maxWidth: 44,
                    child: Transform.translate(
                      offset: const Offset(-4, 0),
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
                                '$introAssets/back_arrow.svg',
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
                const Expanded(
                  child: Text(
                    'Exam Details',
                    style: TextStyle(
                      fontSize: 14,
                      height: 17.5 / 14,
                      fontWeight: FontWeight.w600,
                      color: introOnSurface,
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
                      placeholderAsset: introAvatarPlaceholder,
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
