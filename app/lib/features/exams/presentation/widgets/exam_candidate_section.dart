import 'package:flutter/material.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/app_avatar.dart';
import 'exam_intro_tokens.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/exam.dart';
import '../providers/exam_intro_status.dart';

class ExamCandidateSection extends StatelessWidget {
  const ExamCandidateSection({
    super.key,
    required this.user,
    required this.availability,
    required this.exam,
  });

  final AppUser? user;
  final ExamAvailability availability;
  final Exam exam;

  @override
  Widget build(BuildContext context) {
    final (chipLabel, chipBg, chipFg) = switch (availability) {
      ExamAvailability.available => (
        'Ready to test',
        introSuccess,
        introOnSuccess,
      ),
      ExamAvailability.submitted => (
        'Submitted',
        introPrimaryContainer,
        introOnPrimaryContainer,
      ),
      ExamAvailability.upcoming => (
        exam.startsAt != null
            ? 'Opens ${Fmt.date(exam.startsAt)}'
            : 'Not open yet',
        const Color(0xFFFFE8B3),
        const Color(0xFF5C3B00),
      ),
      ExamAvailability.closed => (
        'Closed',
        introSurfaceContainer,
        introTextSecondary,
      ),
      ExamAvailability.unavailable => (
        exam.questions.isEmpty ? 'Not published' : 'Unavailable',
        introSurfaceContainer,
        introTextSecondary,
      ),
    };

    final meta = <String>[
      if ((user?.universityId ?? '').isNotEmpty)
        'NUB ID: ${user!.universityId}',
      if ((user?.department ?? '').isNotEmpty) 'Faculty of ${user!.department}',
    ];
    if (meta.isEmpty && (user?.email ?? '').isNotEmpty) meta.add(user!.email);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Candidate & System Validation',
                  style: TextStyle(
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w600,
                    color: introOnSurface,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  chipLabel,
                  style: TextStyle(
                    fontSize: 11,
                    height: 14 / 11,
                    fontWeight: FontWeight.w600,
                    color: chipFg,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: introCardShadow,
          ),
          child: Row(
            children: [
              DecoratedBox(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: introSoftShadow,
                ),
                child: AppAvatar(
                  url: user?.avatarUrl,
                  initials: user?.initials ?? '',
                  size: 48,
                  placeholderAsset: introAvatarPlaceholder,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.fullName ?? 'Student',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 20 / 14,
                        fontWeight: FontWeight.w600,
                        color: introOnSurface,
                      ),
                    ),
                    if (meta.isNotEmpty)
                      Text(
                        meta.join(' • '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 18 / 13,
                          color: introTextSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
