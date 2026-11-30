import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../reports/presentation/providers/reports_providers.dart';
import '../../domain/entities/placement.dart';
import '../providers/placements_providers.dart';
import '../widgets/student_card.dart';
import '../widgets/students_filter_chips.dart';
import '../widgets/students_header.dart';
import '../widgets/students_search_bar.dart';
import '../widgets/students_stats_ribbon.dart';
import '../widgets/students_tokens.dart';

/// Mentor "My Students" tab (Figma 76:7528).
class MentorStudentsScreen extends ConsumerStatefulWidget {
  const MentorStudentsScreen({super.key});

  @override
  ConsumerState<MentorStudentsScreen> createState() =>
      _MentorStudentsScreenState();
}

class _MentorStudentsScreenState extends ConsumerState<MentorStudentsScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _query = '';
  StudentsFilter _filter = StudentsFilter.all;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _query = v.trim().toLowerCase());
    });
  }

  Future<void> _refresh() async {
    ref.invalidate(mentorPlacementsProvider);
    ref.invalidate(mentorReportEntriesProvider);
    try {
      await ref.read(mentorPlacementsProvider.future);
    } catch (_) {}
  }

  List<Placement> _apply(List<Placement> all) {
    Iterable<Placement> list = all;
    switch (_filter) {
      case StudentsFilter.all:
        break;
      case StudentsFilter.atRisk:
        list = list.where((p) => p.atRisk);
      case StudentsFilter.active:
        list = list.where((p) => p.isActive);
      case StudentsFilter.top:
        list = list.where(isTopPerformer);
    }
    if (_query.isNotEmpty) {
      list = list.where(
        (p) =>
            p.student.name.toLowerCase().contains(_query) ||
            (p.student.department ?? '').toLowerCase().contains(_query) ||
            p.companyName.toLowerCase().contains(_query),
      );
    }
    return list.toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final placementsAsync = ref.watch(mentorPlacementsProvider);
    final reportsAsync = ref.watch(mentorReportEntriesProvider);
    final placements = placementsAsync.value;

    var greeting = 'Hello';
    if (user != null) {
      final title = (user.title ?? '').trim();
      final first = user.firstName.isNotEmpty ? user.firstName : user.fullName;
      greeting = 'Hello, ${title.isEmpty ? first : '$title $first'}';
    }

    // Per-placement report info (for the weekly-logs stat and pending notes).
    final reports = reportsAsync.value;
    final loggedThisWeek = <String>{};
    final pendingReview = <String>{};
    if (reports != null) {
      for (final e in reports) {
        if (inThisWeek(e.report.date)) loggedThisWeek.add(e.placement.id);
        if (e.report.isPending) pendingReview.add(e.placement.id);
      }
    }

    final slivers = <Widget>[
      const SliverToBoxAdapter(child: SizedBox(height: 13)),
      SliverToBoxAdapter(
        child: StudentsHeader(
          greeting: greeting,
          onBell: () => context.push(Routes.notifications),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 25)),
      SliverToBoxAdapter(
        child: StudentsSearchBar(controller: _search, onChanged: _onSearch),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 25)),
      SliverToBoxAdapter(
        child: StudentsFilterChips(
          selected: _filter,
          all: placements?.length,
          active: placements?.where((p) => p.isActive).length,
          top: placements?.where(isTopPerformer).length,
          onSelect: (f) => setState(() => _filter = f),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 11)),
      SliverToBoxAdapter(
        child: StudentsStatsRibbon(
          placements: placements,
          loggedThisWeek: reports == null ? null : loggedThisWeek.length,
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 12)),
    ];

    if (placements == null) {
      slivers.add(
        SliverToBoxAdapter(
          child: AsyncView<List<Placement>>(
            value: placementsAsync,
            compact: true,
            onRetry: () => ref.invalidate(mentorPlacementsProvider),
            data: (_) => const SizedBox.shrink(),
          ),
        ),
      );
    } else {
      final visible = _apply(placements);
      if (visible.isEmpty) {
        slivers.add(
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.groups_outlined,
              message: placements.isEmpty
                  ? 'No students are assigned to you yet.\nThey will appear here once placements start.'
                  : 'No students match your search or filter.',
            ),
          ),
        );
      } else {
        slivers.add(
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            sliver: SliverList.separated(
              itemCount: visible.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final p = visible[i];
                String? note;
                if (reports != null) {
                  if (!loggedThisWeek.contains(p.id)) {
                    note = 'Weekly Log Pending';
                  } else if (pendingReview.contains(p.id)) {
                    note = 'Log Review Pending';
                  }
                }
                return StudentCard(placement: p, pendingNote: note);
              },
            ),
          ),
        );
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          color: msPrimary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: slivers,
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------- header
