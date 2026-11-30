import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/figma_icon.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../domain/entities/placement.dart';
import 'student_details_tokens.dart';

class StudentCompanyCard extends ConsumerWidget {
  const StudentCompanyCard({super.key, required this.placement});

  final Placement placement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = placement;
    final role =
        p.opportunityTitle ?? (p.track == null ? null : '${p.track} Intern');
    final supervisor = (p.supervisorName ?? '').isNotEmpty
        ? p.supervisorName!
        : 'Not assigned';
    var mentor = p.mentorDisplayName;
    if (mentor == null) {
      final me = ref.watch(currentUserProvider);
      mentor = me == null
          ? 'Not assigned'
          : [me.title, me.fullName].whereType<String>().join(' ').trim();
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: sdSurfaceLow,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FigmaIcon('$sdAssets/company.svg', width: 15, height: 15),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.companyName.trim().isEmpty
                          ? 'Company not set'
                          : p.companyName.trim(),
                      style: sdText(
                        14,
                        FontWeight.w600,
                        sdOnSurface,
                        height: 20 / 14,
                      ),
                    ),
                    if (role != null)
                      Text(
                        'Role: $role',
                        style: sdText(
                          11,
                          FontWeight.w500,
                          sdSecondary,
                          height: 14 / 11,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Design widths 178.8 / 119.2 with a 4 px gap → flex 3 : 2.
          Row(
            children: [
              Expanded(
                flex: 3,
                child: _Person(
                  icon: const FigmaIcon('$sdAssets/supervisor_badge.svg'),
                  label: 'Supervisor: ',
                  value: supervisor,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                flex: 2,
                child: _Person(
                  icon: const FigmaIcon('$sdAssets/graduation_cap.svg'),
                  label: 'Mentor: ',
                  value: mentor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Person extends StatelessWidget {
  const _Person({required this.icon, required this.label, required this.value});

  final Widget icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      icon,
      const SizedBox(width: 6),
      Flexible(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: label,
                style: sdText(
                  12,
                  FontWeight.w400,
                  sdOnSurfaceVariant,
                  height: 16 / 12,
                ),
              ),
              TextSpan(
                text: value,
                style: sdText(
                  12,
                  FontWeight.w500,
                  sdOnSurface,
                  height: 16 / 12,
                ),
              ),
            ],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
