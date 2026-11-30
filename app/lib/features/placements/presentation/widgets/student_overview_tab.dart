import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../attendance/presentation/providers/attendance_providers.dart';
import '../../domain/entities/mentor_note.dart';
import '../../domain/entities/placement.dart';
import '../providers/placements_providers.dart';
import '../providers/student_details_providers.dart';
import 'student_attendance_card.dart';
import 'student_details_tokens.dart';
import 'student_notes_card.dart';
import 'student_performance_card.dart';
import 'student_pipeline_card.dart';

/// "Overview" tab of the student details screen.
class StudentOverviewTab extends ConsumerWidget {
  const StudentOverviewTab({
    super.key,
    required this.placement,
    required this.onEditNote,
    this.computedScore,
  });

  final Placement placement;
  final num? computedScore;
  final void Function(MentorNote? note) onEditNote;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = placement;
    final id = p.id;
    final attendance = ref.watch(placementAttendanceProvider(id));
    final notes = ref.watch(mentorNotesProvider);
    final graded = ref.watch(latestGradedProvider(id));

    int? attended = p.attendedSessions;
    int? total = p.totalSessions;
    final records = attendance.value;
    if (records != null && records.isNotEmpty) {
      total = records.length;
      attended = records.where((r) => r.isPresent).length;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: StudentAttendanceCard(
                    attended: attended,
                    total: total,
                    loading:
                        attendance.isLoading &&
                        records == null &&
                        total == null,
                    placement: p,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StudentPerformanceCard(
                    score: computedScore ?? p.performanceScore,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: sdGap),
        StudentPipelineCard(placement: p),
        const SizedBox(height: sdGap),
        StudentNotesCard(
          note: notes[id],
          graded: graded.value,
          onEdit: () => onEditNote(notes[id]),
        ),
      ],
    );
  }
}
