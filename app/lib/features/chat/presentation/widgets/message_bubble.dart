import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../domain/entities/chat_message.dart';
import 'chat_tokens.dart';

const _muted = Color(0x755B5454);

class ChatDayLabel extends StatelessWidget {
  const ChatDayLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primaryA15,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    ),
  );
}

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.mine,
    required this.showName,
  });

  final ChatMessage message;
  final bool mine;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width * 0.75;
    const r = Radius.circular(20);
    const tail = Radius.circular(6);
    final text = message.retracted ? 'This message was deleted' : message.body;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          if (showName)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 12, bottom: 4),
              child: Text(
                message.senderName,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: mine ? AppColors.primary : kChatTheirBubble,
                borderRadius: BorderRadiusDirectional.only(
                  topStart: r,
                  topEnd: r,
                  bottomStart: mine ? r : tail,
                  bottomEnd: mine ? tail : r,
                ),
              ),
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.35,
                  fontStyle: message.retracted
                      ? FontStyle.italic
                      : FontStyle.normal,
                  color: mine ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ),
          ),
          if (message.createdAt != null)
            Padding(
              padding: const EdgeInsets.only(top: 3, left: 6, right: 6),
              child: Text(
                Fmt.timeShort(message.createdAt),
                style: const TextStyle(fontSize: 10, color: _muted),
              ),
            ),
        ],
      ),
    );
  }
}
