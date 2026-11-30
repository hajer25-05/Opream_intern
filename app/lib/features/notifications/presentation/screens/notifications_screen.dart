import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../di/notifications_di.dart';
import '../../domain/entities/app_notification.dart';
import '../providers/notifications_providers.dart';
import '../widgets/notification_card.dart';

// Not in Figma — built in the app's visual language (white page, Inter,
// #1D4DA1, 20-radius outlined cards). Shared by students and mentors.

const _muted = Color(0x755B5454);

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _marking = false;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      final mentor = ref.read(authControllerProvider).isMentor;
      context.go(mentor ? Routes.mentorHome : Routes.studentHome);
    }
  }

  Future<void> _markAll(List<AppNotification> list) async {
    final ids = list
        .where((n) => !n.read && n.id.isNotEmpty)
        .map((n) => n.id)
        .toList();
    if (ids.isEmpty || _marking) return;
    setState(() => _marking = true);
    final ok = await runAction(
      context,
      () => ref.read(markNotificationsReadProvider)(ids),
      success: 'All notifications marked as read',
    );
    if (ok) _invalidate();
    if (mounted) setState(() => _marking = false);
  }

  void _invalidate() {
    ref.invalidate(notificationsProvider);
    ref.invalidate(notificationsUnreadTotalProvider);
  }

  static final _threadLink = RegExp(r'^/threads/([^/?#]+)');

  /// Marks the notification read, then follows its link when it points at a
  /// chat thread (e.g. category 'message' → `/threads/<id>`).
  Future<void> _open(AppNotification n) async {
    if (!n.read && n.id.isNotEmpty) {
      final ok = await runAction(
        context,
        () => ref.read(markNotificationsReadProvider)([n.id]),
      );
      if (ok) _invalidate();
    }
    final threadId = _threadLink.firstMatch(n.link ?? '')?.group(1);
    if (threadId == null || !mounted) return;
    context.push(
      Routes.chat(threadId, title: n.body.isNotEmpty ? n.body : null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(notificationsProvider);
    final hasUnread = value.maybeWhen(
      data: (l) => l.any((n) => !n.read),
      orElse: () => false,
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _back,
                    tooltip: 'Back',
                    icon: const FigmaIcon(
                      'assets/figma/application_details/back_arrow.svg',
                      width: 24,
                      height: 24,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Expanded(
                    child: Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: hasUnread && !_marking
                        ? () => _markAll(value.requireValue)
                        : null,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      disabledForegroundColor: _muted,
                      textStyle: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Mark all as read'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  _invalidate();
                  try {
                    await ref.read(notificationsProvider.future);
                  } catch (_) {}
                },
                child: AsyncView<List<AppNotification>>(
                  value: value,
                  onRetry: () => ref.invalidate(notificationsProvider),
                  data: (list) {
                    if (list.isEmpty) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          EmptyState(
                            icon: Icons.notifications_none_rounded,
                            message:
                                "You're all caught up.\nNew notifications will appear here.",
                          ),
                        ],
                      );
                    }
                    return ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => NotificationCard(
                        n: list[i],
                        onTap: () => _open(list[i]),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
