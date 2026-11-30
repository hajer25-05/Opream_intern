import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/application.dart';
import 'application_card.dart';
import 'applications_tabs.dart';

/// Keeps loading / empty / error states pull-to-refreshable.
class ApplicationsScrollable extends StatelessWidget {
  const ApplicationsScrollable({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.symmetric(horizontal: 16),
    children: [child],
  );
}

/// The filtered list of application cards, or the per-tab empty state.
class ApplicationsList extends StatelessWidget {
  const ApplicationsList({super.key, required this.items, required this.tab});

  final List<Application> items;
  final ApplicationsTab tab;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      final message = switch (tab) {
        ApplicationsTab.all => 'No applications yet',
        ApplicationsTab.inProgress => 'Nothing in progress',
        ApplicationsTab.completed => 'No completed applications yet',
      };
      return ApplicationsScrollable(
        child: _Empty(message: message, showBrowse: tab == ApplicationsTab.all),
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 17),
      itemBuilder: (context, i) => ApplicationCard(app: items[i]),
    );
  }
}

/// Not designed: centred 14 px #5B5454 message (spec suggestion), with the
/// browse action kept right under it.
class _Empty extends StatelessWidget {
  const _Empty({required this.message, required this.showBrowse});

  final String message;
  final bool showBrowse;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.description_outlined,
          size: 40,
          color: AppColors.primaryA50,
        ),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        if (showBrowse) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.go(Routes.studentInternships),
            child: const Text(
              'Browse internships',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
