import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/components/components.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../domain/entities/student_exam_entry.dart';
import '../providers/exam_intro_status.dart';

/// Badge icon from title keywords (same rule as the applications list).
String _badgeIcon(String text) {
  final t = text.toLowerCase();
  if (RegExp(r'\b(ui|ux)\b|design').hasMatch(t)) {
    return 'assets/figma/applications/edit_pencil.svg';
  }
  if (RegExp(r'data|analys|analytic').hasMatch(t)) {
    return 'assets/figma/applications/calendar.svg';
  }
  return 'assets/figma/applications/file_dock.svg';
}

class ExamCard extends StatelessWidget {
  const ExamCard({super.key, required this.entry, required this.onTap});

  final StudentExamEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final exam = entry.exam;
    final app = entry.application;
    final availability = examAvailability(exam, application: app);
    final role = (exam?.opportunityTitle.isNotEmpty ?? false)
        ? exam!.opportunityTitle
        : app.title;
    final company = (exam?.companyName.isNotEmpty ?? false)
        ? exam!.companyName
        : app.companyName;
    final title = (exam?.title.trim().isNotEmpty ?? false)
        ? exam!.title.trim()
        : (role.isNotEmpty ? '$role Assessment' : 'Assessment');
    final subtitle = [company, role].where((s) => s.isNotEmpty).join(' • ');

    final (dateLabel, date) = switch (availability) {
      ExamAvailability.submitted => ('Submitted ', app.examCompletedAt),
      ExamAvailability.upcoming => ('Opens ', exam?.startsAt),
      ExamAvailability.closed => ('Closed ', exam?.endsAt),
      // No date that means something for the exam -> no date (the application's
      // createdAt would read like an exam date).
      ExamAvailability.available => ('Due ', exam?.endsAt),
      ExamAvailability.unavailable => ('', null),
    };
    final dateText = date == null ? '' : '$dateLabel${Fmt.cardDate(date)}';
    final meta = exam == null
        ? ''
        : '${exam.durationMinutes} min • ${exam.questions.length} ${exam.questions.length == 1 ? 'Q' : 'Qs'}';

    return AppCard(
      color: Colors.white,
      borderColor: AppColors.primaryA35,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 116),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 15, 11, 30),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryA35,
                      shape: BoxShape.circle,
                    ),
                    child: FigmaIcon(
                      _badgeIcon('$title $role'),
                      width: 24,
                      height: 24,
                    ),
                  ),
                  const SizedBox(width: 30),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 5),
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle.isEmpty ? ' ' : subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 6),
                          child: Row(
                            children: [
                              _StatusPill(availability),
                              if (meta.isNotEmpty) ...[
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(
                                    meta,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (dateText.isNotEmpty)
              PositionedDirectional(
                end: 11,
                bottom: 8,
                child: Text(
                  dateText,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0x755B5454),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.availability);

  final ExamAvailability availability;

  @override
  Widget build(BuildContext context) {
    final (fill, border, text) = switch (availability) {
      ExamAvailability.available => (
        const Color(0x4F1D4DA1),
        const Color(0x921D4DA1),
        AppColors.primary,
      ),
      ExamAvailability.upcoming => (
        const Color(0x80F59E0B),
        AppColors.warning,
        AppColors.warning,
      ),
      ExamAvailability.submitted => (
        AppColors.successA30,
        AppColors.success,
        AppColors.success,
      ),
      ExamAvailability.closed => (
        const Color(0x335B5454),
        AppColors.textSecondary,
        AppColors.textSecondary,
      ),
      ExamAvailability.unavailable => (
        const Color(0x80DC2626),
        AppColors.danger,
        AppColors.danger,
      ),
    };
    return StatusPill(
      label: examAvailabilityLabel(availability),
      fillColor: fill,
      borderColor: border,
      textColor: text,
    );
  }
}
