import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../notifications/domain/entities/app_notification.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../../reports/presentation/providers/reports_providers.dart';
import 'activity_card.dart';
import 'mentor_activity.dart';
import 'mentor_empty_card.dart';
import 'mentor_home_style.dart';

class RecentActivitySection extends ConsumerWidget {
  const RecentActivitySection({super.key, required this.now});

  final DateTime Function() now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final reports = ref.watch(mentorReportEntriesProvider);

    void retry() {
      ref.invalidate(notificationsProvider);
      ref.invalidate(mentorReportEntriesProvider);
    }

    Widget body;
    if (!notifications.hasValue && !reports.hasValue) {
      if (notifications.isLoading || reports.isLoading) {
        body = const LoadingState(compact: true);
      } else {
        final error =
            notifications.error ??
            reports.error ??
            'Could not load recent activity.';
        body = ErrorState(
          message: toAppException(error).message,
          onRetry: retry,
          compact: true,
        );
      }
    } else {
      final notes = notifications.value ?? const <AppNotification>[];
      final items = <MentorActivity>[
        ...notes.map(MentorActivity.fromNotification),
        ...?reports.value
            ?.where((e) => !MentorActivity.coveredByNotification(e, notes))
            .map(MentorActivity.fromReport),
      ]..sort((a, b) => (b.at ?? DateTime(0)).compareTo(a.at ?? DateTime(0)));
      final shown = items.take(3).toList();
      body = shown.isEmpty
          ? const MentorEmptyCard(
              icon: FigmaIcon(kMhReportIcon, width: 24, height: 24),
              message: 'No recent activity yet.',
            )
          : ActivityCard(items: shown, now: now());
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: body,
    );
  }
}
