import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/components/components.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import 'profile_common.dart';

class NotificationsTile extends ConsumerWidget {
  const NotificationsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Prefer the backend's envelope total; the client count only sees page 1.
    final int? serverTotal = ref.watch(notificationsUnreadTotalProvider).value;
    final int unread = serverTotal ?? ref.watch(unreadCountProvider);
    return _RowTile(
      leading: const FigmaIcon(
        'assets/figma/student_home/bell.svg',
        width: 24,
        height: 24,
      ),
      label: 'Notifications',
      trailing: unread > 0 ? ProfileCountBadge(unread) : null,
      onTap: () => context.push(Routes.notifications),
    );
  }
}

/// Always visible: the attendance screen handles the no-placement state.
class AttendanceTile extends StatelessWidget {
  const AttendanceTile({super.key});

  @override
  Widget build(BuildContext context) => _RowTile(
    leading: const FigmaIcon(
      'assets/figma/applications/calendar.svg',
      width: 24,
      height: 24,
    ),
    label: 'Attendance',
    onTap: () => context.push(Routes.studentAttendance),
  );
}

class LogoutTile extends ConsumerWidget {
  const LogoutTile({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final ok = await confirmDialog(
      context,
      title: 'Log out',
      message: 'Are you sure you want to log out?',
      confirm: 'Log out',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    await runAction(
      context,
      () => ref.read(authControllerProvider.notifier).logout(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => _RowTile(
    leading: const Icon(
      Icons.logout_rounded,
      size: 22,
      color: AppColors.danger,
    ),
    label: 'Log out',
    color: AppColors.danger,
    showChevron: false,
    onTap: () => _logout(context, ref),
  );
}

class _RowTile extends StatelessWidget {
  const _RowTile({
    required this.leading,
    required this.label,
    required this.onTap,
    this.trailing,
    this.color = AppColors.textPrimary,
    this.showChevron = true,
  });

  final Widget leading;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  final Color color;
  final bool showChevron;

  @override
  Widget build(BuildContext context) => AppCard(
    color: Colors.white,
    onTap: onTap,
    height: 54,
    padding: const EdgeInsetsDirectional.only(start: 16, end: 12),
    child: Row(
      children: [
        SizedBox(width: 24, height: 24, child: Center(child: leading)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
        ?trailing,
        if (showChevron) ...[
          const SizedBox(width: 6),
          const Icon(
            Icons.chevron_right_rounded,
            size: 22,
            color: AppColors.textSecondary,
          ),
        ],
      ],
    ),
  );
}
