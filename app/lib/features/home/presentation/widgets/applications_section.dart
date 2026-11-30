import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../applications/domain/entities/application.dart';
import '../../../applications/presentation/providers/applications_providers.dart';
import '../../../../shared/widgets/async_view.dart';
import 'application_card.dart';
import 'home_empty_line.dart';

class ApplicationsSection extends ConsumerWidget {
  const ApplicationsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(myApplicationsProvider);
    return AsyncView<List<Application>>(
      value: value,
      compact: true,
      onRetry: () => ref.invalidate(myApplicationsProvider),
      data: (list) {
        if (list.isEmpty) {
          return const HomeEmptyLine(
            "You haven't applied to any internships yet.",
          );
        }
        final items = list.take(2).toList();
        return Column(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              ApplicationCard(application: items[i], index: i),
            ],
          ],
        );
      },
    );
  }
}
