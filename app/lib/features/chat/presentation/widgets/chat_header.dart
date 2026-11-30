import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/figma_icon.dart';
import 'chat_tokens.dart';

class ChatHeader extends StatelessWidget {
  const ChatHeader({
    super.key,
    required this.title,
    required this.initials,
    required this.onBack,
  });

  final String title;
  final String initials;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 16, 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: kChatDivider)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            tooltip: 'Back',
            icon: const FigmaIcon(
              'assets/figma/application_details/back_arrow.svg',
              width: 24,
              height: 24,
            ),
          ),
          const SizedBox(width: 2),
          AppAvatar(
            initials: initials,
            size: 36,
            background: AppColors.primaryA30,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
