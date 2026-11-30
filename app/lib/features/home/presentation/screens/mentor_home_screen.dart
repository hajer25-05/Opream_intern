import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../../placements/presentation/providers/placements_providers.dart';
import '../../../reports/presentation/providers/reports_providers.dart';
import '../../../../shared/widgets/components/components.dart';
import '../widgets/assigned_students_section.dart';
import '../widgets/mentor_hero_banner.dart';
import '../widgets/mentor_home_style.dart';
import '../widgets/mentor_home_header.dart';
import '../widgets/mentor_section_header.dart';
import '../widgets/recent_activity_section.dart';

DateTime _systemNow() => DateTime.now();

/// Mentor dashboard: greeting, student search entry, hero banner, the first
/// assigned students and a recent-activity feed.
class MentorHomeScreen extends ConsumerWidget {
  const MentorHomeScreen({super.key, this.now});

  /// Clock for the relative timestamps ("2 hours ago"); defaults to
  /// [DateTime.now]. Tests pin it so goldens are stable.
  final DateTime Function()? now;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(mentorPlacementsProvider);
    ref.invalidate(notificationsProvider);
    ref.invalidate(mentorReportEntriesProvider);
    try {
      await ref.read(mentorPlacementsProvider.future);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Vertical rhythm (SafeArea y = Figma y - 47): greeting 26, bell 20,
    // search 81, banner 140, "Assigned Students" 311, cards 345/422/499,
    // "Recent Activity" 580, activity card 609. Every box lands on a whole
    // pixel (text rows sit in [MentorLineBox]es at the Figma box heights) so the
    // 1 px strokes and 2 px bars render crisp instead of split across rows.
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => _refresh(ref),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                const MentorHomeHeader(),
                const SizedBox(height: 16),
                SearchEntry(
                  iconAsset: kMhSearchAsset,
                  hintText: 'Search students…',
                  semanticLabel: 'Search students',
                  startInset: 10,
                  iconGap: 10,
                  stadium: true,
                  fillColor: kMhSearchFill,
                  borderColor: kMhSearchBorder,
                  hintStyle: kMhHint,
                  onTap: () => context.go(Routes.mentorStudents),
                ),
                const SizedBox(height: 24),
                const MentorHeroBanner(),
                MentorSectionHeader(
                  title: 'Assigned Students',
                  start: 21,
                  end: 24,
                  gapAbove: 19,
                  gapBelow: 10,
                  onSeeAll: () => context.go(Routes.mentorStudents),
                ),
                const AssignedStudentsSection(),
                MentorSectionHeader(
                  title: 'Recent Activity',
                  start: 17,
                  end: 24,
                  gapAbove: 18,
                  gapBelow: 5,
                  onSeeAll: () => context.push(Routes.notifications),
                ),
                RecentActivitySection(now: now ?? _systemNow),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- header
