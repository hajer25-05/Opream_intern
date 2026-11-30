import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../sessions/domain/entities/training_session.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../providers/student_home_providers.dart';
import 'student_home_style.dart';

class TodayTrainingSection extends ConsumerWidget {
  const TodayTrainingSection({super.key, required this.now});

  final DateTime Function() now;

  /// Next session still to come (or in progress) today; cancelled ones skipped.
  static TrainingSession? _next(List<TrainingSession> list, DateTime at) {
    final open =
        list.where((s) {
          if (s.isCancelled) return false;
          final end = s.endTime ?? s.startTime;
          return end == null || !end.isBefore(at);
        }).toList()..sort((a, b) {
          final x = a.startTime, y = b.startTime;
          if (x == null && y == null) return 0;
          if (x == null) return 1;
          if (y == null) return -1;
          return x.compareTo(y);
        });
    return open.isEmpty ? null : open.first;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Loading / error / no active placement: render nothing so the designed
    // home layout stays exactly as in Figma.
    final placement = ref.watch(studentHomeActivePlacementProvider).value;
    if (placement == null) return const SizedBox.shrink();
    final at = now();
    final day = DateTime(at.year, at.month, at.day);
    final sessions = ref.watch(studentHomeDaySessionsProvider(day));
    final next = sessions.hasValue ? _next(sessions.requireValue, at) : null;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 12),
      child: TodayTrainingCard(
        session: next,
        loading: sessions.isLoading && !sessions.hasValue,
        failed: sessions.hasError && !sessions.hasValue,
      ),
    );
  }
}

class TodayTrainingCard extends StatelessWidget {
  const TodayTrainingCard({
    super.key,
    required this.session,
    required this.loading,
    required this.failed,
  });

  final TrainingSession? session;
  final bool loading;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final s = session;
    final String title;
    final String sub;
    if (s != null) {
      title = s.title.trim().isEmpty ? 'Training session' : s.title.trim();
      sub = Fmt.timeRange(s.startTime, s.endTime);
    } else if (loading) {
      title = "Loading today's sessions…";
      sub = '';
    } else if (failed) {
      title = "Couldn't load today's sessions";
      sub = 'Tap to open attendance';
    } else {
      title = 'No more sessions today';
      sub = 'Tap to view your attendance';
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Semantics(
        button: true,
        label: "Today's training, $title${sub.isEmpty ? '' : ', $sub'}",
        child: Material(
          color: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: kStudentHomeCardBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push(Routes.studentAttendance),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(15, 12, 12, 12),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryA15,
                      shape: BoxShape.circle,
                    ),
                    child: const FigmaIcon(
                      'assets/figma/applications/calendar.svg',
                      width: 22,
                      height: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Today's training",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: studentHomeInter(
                            12,
                            FontWeight.w600,
                            AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: studentHomeInter(
                            12,
                            FontWeight.w600,
                            AppColors.textPrimary,
                          ),
                        ),
                        if (sub.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            sub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: studentHomeInter(
                              12,
                              FontWeight.w400,
                              AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (s != null) ...[
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 32,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          minimumSize: const Size(0, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          textStyle: const TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0,
                          ),
                        ),
                        onPressed: () => context.push(
                          Routes.attendanceScan(sessionId: s.id),
                        ),
                        child: const Text('Check in'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Section header
