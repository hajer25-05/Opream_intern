import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/components/components.dart';
import '../../domain/entities/app_notification.dart';

const _unreadFill = Color(0x0F1D4DA1); // rgba(29,77,161,0.06)
const _muted = Color(0x755B5454);

class NotificationCard extends StatelessWidget {
  const NotificationCard({super.key, required this.n, required this.onTap});

  final AppNotification n;
  final VoidCallback onTap;

  IconData get _icon {
    final t = '${n.type} ${n.title}'.toLowerCase();
    if (t.contains('offer')) return Icons.local_offer_outlined;
    if (t.contains('interview')) return Icons.videocam_outlined;
    if (t.contains('exam') || t.contains('assess')) return Icons.quiz_outlined;
    if (t.contains('task')) return Icons.task_alt_rounded;
    if (t.contains('session')) return Icons.event_outlined;
    if (t.contains('message') || t.contains('thread')) {
      return Icons.chat_bubble_outline_rounded;
    }
    if (t.contains('application')) return Icons.description_outlined;
    return Icons.notifications_none_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final unread = !n.read;
    return AppCard(
      color: unread ? _unreadFill : Colors.white,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(
            size: 30,
            color: AppColors.primaryA35,
            child: Icon(_icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        n.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: unread
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      Fmt.ago(n.createdAt),
                      style: const TextStyle(fontSize: 10, color: _muted),
                    ),
                    if (unread) ...[
                      const SizedBox(width: 6),
                      Container(
                        margin: const EdgeInsets.only(top: 3),
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                if (n.body.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    n.body,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
