import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../placements/domain/entities/placement.dart';
import '../../../placements/presentation/providers/placements_providers.dart';
import 'assigned_student_card.dart';
import 'mentor_empty_card.dart';
import 'mentor_home_style.dart';

class AssignedStudentsSection extends ConsumerWidget {
  const AssignedStudentsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placements = ref.watch(mentorPlacementsProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AsyncView<List<Placement>>(
        value: placements,
        compact: true,
        onRetry: () => ref.invalidate(mentorPlacementsProvider),
        data: (list) {
          if (list.isEmpty) {
            return const MentorEmptyCard(
              icon: FigmaIcon(
                kMhStudentsIcon,
                width: 22,
                height: 11,
                color: AppColors.primary,
              ),
              message: 'No students assigned to you yet.',
            );
          }
          final shown = list.take(3).toList();
          return Column(
            children: [
              for (var i = 0; i < shown.length; i++) ...[
                if (i > 0) const SizedBox(height: 14),
                AssignedStudentCard(placement: shown[i], index: i),
              ],
            ],
          );
        },
      ),
    );
  }
}
