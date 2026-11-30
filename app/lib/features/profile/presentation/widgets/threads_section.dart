import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../../shared/widgets/components/components.dart';
import '../../../chat/domain/entities/chat_thread.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../chat/presentation/widgets/thread_initials.dart';
import 'profile_common.dart';

class ThreadsSection extends ConsumerWidget {
  const ThreadsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final threads = ref.watch(threadsProvider);
    return AsyncView<List<ChatThread>>(
      value: threads,
      compact: true,
      onRetry: () => ref.invalidate(threadsProvider),
      data: (list) {
        if (list.isEmpty) {
          return const ProfileEmptyCard(
            icon: Icons.chat_bubble_outline_rounded,
            message:
                'No conversations yet. Messages from your mentor will appear here.',
          );
        }
        return Column(
          children: [
            for (var i = 0; i < list.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              ThreadCard(thread: list[i]),
            ],
          ],
        );
      },
    );
  }
}

class ThreadCard extends StatelessWidget {
  const ThreadCard({super.key, required this.thread});

  final ChatThread thread;

  @override
  Widget build(BuildContext context) {
    final people = thread.participants.where((p) => p.isNotEmpty).join(', ');
    // The live /api/threads payload has no message preview or participants, so
    // fall back to a neutral hint rather than claiming the thread is empty.
    final preview =
        thread.lastMessage ??
        (people.isNotEmpty
            ? people
            : thread.updatedAt == null
            ? 'No messages yet'
            : 'Tap to open conversation');
    return AppCard(
      color: Colors.white,
      onTap: () => context.push(Routes.chat(thread.id, title: thread.subject)),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(
        children: [
          AppAvatar(
            initials: initialsOf(thread.subject),
            size: 40,
            background: AppColors.primaryA30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  thread.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  preview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: thread.unread > 0
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Fmt.ago(thread.updatedAt),
                style: const TextStyle(fontSize: 10, color: kProfileMuted),
              ),
              const SizedBox(height: 6),
              if (thread.unread > 0)
                ProfileCountBadge(thread.unread)
              else
                const SizedBox(height: 20),
            ],
          ),
        ],
      ),
    );
  }
}
