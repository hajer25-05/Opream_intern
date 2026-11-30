import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/async_view.dart';
import '../../../placements/domain/entities/placement.dart';
import '../../../sessions/domain/entities/training_session.dart';
import '../../domain/entities/attendance_overview.dart';
import '../../domain/entities/attendance_record.dart';
import '../providers/student_attendance_providers.dart';
import '../widgets/attendance_empty_states.dart';
import '../widgets/attendance_header.dart';
import '../widgets/attendance_history_card.dart';
import '../widgets/attendance_primitives.dart';
import '../widgets/attendance_session_card.dart';
import '../widgets/attendance_summary_card.dart';
import '../widgets/student_attendance_common.dart';

/// Student attendance: rate summary, today's session(s) with check-in /
/// check-out / excuse, and the attendance history of the active placement.
class StudentAttendanceScreen extends ConsumerWidget {
  const StudentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placement = ref.watch(studentActivePlacementProvider);
    final p = placement.value;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AttendanceHeader(subtitle: p == null ? null : _placementLine(p)),
            Expanded(
              child: RefreshIndicator(
                color: kAttPrimary,
                onRefresh: () async {
                  invalidateStudentAttendance(ref);
                  try {
                    await ref.read(studentActivePlacementProvider.future);
                  } catch (_) {}
                },
                child: AsyncView<Placement?>(
                  value: placement,
                  onRetry: () => ref.invalidate(studentActivePlacementProvider),
                  loading: const AttScroll(children: [LoadingState()]),
                  data: (p) => p == null
                      ? const AttendanceNoPlacement()
                      : _Content(placement: p),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _placementLine(Placement p) => [
    p.companyName,
    p.track ?? p.opportunityTitle,
  ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
}

// ---------------------------------------------------------------------------
// Content
// ---------------------------------------------------------------------------

class _Content extends ConsumerStatefulWidget {
  const _Content({required this.placement});

  final Placement placement;

  @override
  ConsumerState<_Content> createState() => _ContentState();
}

class _ContentState extends ConsumerState<_Content> {
  /// Re-evaluates "Starts in N mins" / "Live now" / late hint / missed while
  /// the screen stays open; reloads the data when the day rolls over.
  Timer? _tick;
  late DateTime _day = _dayOf(ref.read(studentAttendanceClockProvider)());

  static DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      final day = _dayOf(ref.read(studentAttendanceClockProvider)());
      if (day != _day) {
        _day = day;
        invalidateStudentAttendance(ref);
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final placement = widget.placement;
    final overview = ref.watch(studentAttendanceOverviewProvider(placement.id));
    final today = ref.watch(studentTodaySessionsProvider(placement.id));
    final now = ref.watch(studentAttendanceClockProvider)();
    final records = overview.value?.records ?? const <AttendanceRecord>[];
    final startOfDay = DateTime(now.year, now.month, now.day);
    final todayIds = {
      for (final s in today.value ?? const <TrainingSession>[]) s.id,
    };
    final history =
        records
            .where(
              (r) =>
                  !todayIds.contains(r.sessionId) &&
                  (r.date == null || r.date!.isBefore(startOfDay)),
            )
            .toList()
          ..sort(
            (a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)),
          );

    return AttScroll(
      children: [
        AsyncView<AttendanceOverview>(
          value: overview,
          compact: true,
          onRetry: () =>
              ref.invalidate(studentAttendanceOverviewProvider(placement.id)),
          data: (o) => AttendanceSummaryCard(overview: o),
        ),
        const SizedBox(height: 24),
        AttSectionTitle(
          'Today',
          trailing: DateFormat('EEE, MMM d').format(now),
        ),
        const SizedBox(height: 12),
        AsyncView<List<TrainingSession>>(
          value: today,
          compact: true,
          onRetry: () =>
              ref.invalidate(studentTodaySessionsProvider(placement.id)),
          data: (list) => list.isEmpty
              ? const AttendanceNoSessionToday()
              : Column(
                  children: [
                    for (final s in list) ...[
                      AttendanceSessionCard(
                        session: s,
                        record: recordFor(s, records),
                        now: now,
                      ),
                      if (s != list.last) const SizedBox(height: 12),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: 24),
        AttSectionTitle(
          'History',
          trailing: history.isEmpty ? null : '${history.length} sessions',
        ),
        const SizedBox(height: 12),
        if (overview.hasValue)
          history.isEmpty
              ? const AttBordered(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: EmptyState(
                    message: 'No attendance recorded yet.',
                    compact: true,
                  ),
                )
              : AttendanceHistoryCard(records: history),
      ],
    );
  }
}
