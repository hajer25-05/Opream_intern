import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../domain/entities/opportunity.dart';
import '../providers/internships_providers.dart';
import 'internship_card.dart';

class InternshipList extends ConsumerWidget {
  const InternshipList({super.key, required this.items});

  final List<Opportunity> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(bookmarksProvider);
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, i) {
        final o = items[i];
        return InternshipCard(
          opportunity: o,
          bookmarked: bookmarks.contains(o.id),
          onTap: () => context.push(Routes.internship(o.id)),
          onBookmark: () => ref.read(bookmarksProvider.notifier).toggle(o.id),
        );
      },
    );
  }
}
