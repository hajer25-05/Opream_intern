import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../applications/presentation/providers/applications_providers.dart';
import '../../../internships/presentation/providers/internships_providers.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../providers/student_home_providers.dart';
import '../../../../shared/widgets/components/components.dart';
import '../widgets/applications_section.dart';
import '../widgets/journey_banner.dart';
import '../widgets/opportunities_section.dart';
import '../widgets/student_home_header.dart';
import '../widgets/student_home_style.dart';
import '../widgets/today_training_section.dart';

/// Student Home tab (Figma 58:1107). The bottom nav comes from the shell.
class StudentHomeScreen extends ConsumerWidget {
  const StudentHomeScreen({super.key, this.now});

  /// Clock for the "Today's training" card (injectable for tests).
  final DateTime Function()? now;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(opportunitiesProvider);
    ref.invalidate(myApplicationsProvider);
    ref.invalidate(notificationsProvider);
    ref.invalidate(studentHomeActivePlacementProvider);
    ref.invalidate(studentHomeDaySessionsProvider);
    try {
      await Future.wait([
        ref.read(opportunitiesProvider.future),
        ref.read(myApplicationsProvider.future),
      ]);
    } catch (_) {
      // Errors are rendered by the sections themselves.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => _refresh(ref),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsetsDirectional.only(top: 13, bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const StudentHomeHeader(),
                const SizedBox(height: 16),
                SearchEntry(
                  iconAsset: '$kStudentHomeAssets/search.svg',
                  hintText: 'Search internships..',
                  semanticLabel: 'Search internships',
                  hintStyle: studentHomeInter(
                    14,
                    FontWeight.w400,
                    AppColors.accentA42,
                  ),
                  onTap: () => context.go(Routes.studentInternships),
                ),
                const SizedBox(height: 24),
                const JourneyBanner(),
                TodayTrainingSection(now: now ?? DateTime.now),
                const SizedBox(height: 20),
                SectionHeader(
                  title: 'Opportunities',
                  onAction: () => context.go(Routes.studentInternships),
                  titleStyle: studentHomeInter(
                    20,
                    FontWeight.w600,
                    AppColors.textDark,
                  ),
                  actionStyle: studentHomeInter(
                    12,
                    FontWeight.w600,
                    AppColors.primary,
                  ),
                ),
                const SizedBox(height: 9),
                const OpportunitiesSection(),
                const SizedBox(height: 17),
                SectionHeader(
                  title: 'Your Applications',
                  onAction: () => context.go(Routes.studentApplications),
                  titleStyle: studentHomeInter(
                    20,
                    FontWeight.w600,
                    AppColors.textDark,
                  ),
                  actionStyle: studentHomeInter(
                    12,
                    FontWeight.w600,
                    AppColors.primary,
                  ),
                ),
                const SizedBox(height: 5),
                const ApplicationsSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------
