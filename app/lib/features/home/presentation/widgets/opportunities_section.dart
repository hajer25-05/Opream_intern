import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../internships/domain/entities/opportunity.dart';
import '../../../internships/presentation/providers/internships_providers.dart';
import '../../../../shared/widgets/async_view.dart';
import 'home_empty_line.dart';
import 'opportunity_card.dart';

class OpportunitiesSection extends ConsumerWidget {
  const OpportunitiesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(opportunitiesProvider);
    return AsyncView<List<Opportunity>>(
      value: value,
      compact: true,
      onRetry: () => ref.invalidate(opportunitiesProvider),
      data: (list) {
        if (list.isEmpty) {
          return const HomeEmptyLine(
            'No opportunities are open right now. Check back soon.',
          );
        }
        final items = list.take(2).toList();
        return Column(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              OpportunityCard(opportunity: items[i], index: i),
            ],
          ],
        );
      },
    );
  }
}
