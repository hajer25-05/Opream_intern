import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../domain/entities/opportunity.dart';
import '../providers/internships_providers.dart';
import '../widgets/internship_filter_chips.dart';
import '../widgets/internship_filters.dart';
import '../widgets/internship_list.dart';
import '../widgets/internships_header.dart';
import '../widgets/internships_search_bar.dart';

/// Student "Internships" tab (Figma 41:457): searchable, filterable list of
/// published opportunities from `GET /api/opportunities`.
class InternshipsListScreen extends ConsumerStatefulWidget {
  const InternshipsListScreen({super.key});

  @override
  ConsumerState<InternshipsListScreen> createState() =>
      _InternshipsListScreenState();
}

class _InternshipsListScreenState extends ConsumerState<InternshipsListScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _query = '';
  InternshipChip _chip = InternshipChip.all;
  InternshipSort _sort = InternshipSort.newest;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _query = value.trim().toLowerCase());
    });
  }

  Future<void> _refresh() async {
    final hadData = ref.read(opportunitiesProvider).hasValue;
    ref.invalidate(opportunitiesProvider);
    try {
      await ref.read(opportunitiesProvider.future);
    } catch (e) {
      // Without data the error state renders from the provider itself; with
      // stale data still on screen, tell the user the refresh failed.
      if (hadData && mounted) showError(context, e);
    }
  }

  Future<void> _openSort() async {
    final picked = await showInternshipSortSheet(context, _sort);
    if (picked != null && mounted) setState(() => _sort = picked);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(opportunitiesProvider);
    // Depending on the enclosing route makes this rebuild when the stack
    // around it changes, so the back arrow never goes stale.
    final route = ModalRoute.of(context);
    final router = GoRouter.maybeOf(context);
    final canPop =
        router?.canPop() ?? route?.canPop ?? Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 7),
            // + 8 inside the 40 px header = glyph 15 below the top
            InternshipsHeader(
              onBack: canPop
                  ? () => router != null
                        ? router.pop()
                        : Navigator.of(context).pop()
                  : null,
            ),
            const SizedBox(height: 4),
            // 8 + 4 = 12 from the glyph to the search field
            InternshipsSearchBar(
              controller: _search,
              onChanged: _onSearchChanged,
              onSort: _openSort,
            ),
            const SizedBox(height: 14),
            InternshipChipsRow(
              selected: _chip,
              onSelected: (c) => setState(() => _chip = c),
            ),
            const SizedBox(height: 26),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _refresh,
                // The error state is handled here (not by AsyncView) so it stays
                // pull-to-refreshable like the loading and empty states.
                child: async.hasError && !async.hasValue
                    ? _Scrollable(
                        child: ErrorState(
                          message: toAppException(async.error!).message,
                          onRetry: () => ref.invalidate(opportunitiesProvider),
                        ),
                      )
                    : AsyncView<List<Opportunity>>(
                        value: async,
                        onRetry: () => ref.invalidate(opportunitiesProvider),
                        loading: const _Scrollable(child: LoadingState()),
                        data: (all) {
                          if (all.isEmpty) {
                            return const _Scrollable(
                              child: EmptyState(
                                icon: Icons.work_outline_rounded,
                                message:
                                    'No internships are open right now.\nPull down to refresh.',
                              ),
                            );
                          }
                          final items = applyInternshipFilters(
                            all,
                            query: _query,
                            chip: _chip,
                            sort: _sort,
                          );
                          if (items.isEmpty) {
                            return _Scrollable(
                              child: Column(
                                children: [
                                  const EmptyState(
                                    icon: Icons.search_off_rounded,
                                    message:
                                        'No internships match your search.',
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      _debounce?.cancel();
                                      _search.clear();
                                      setState(() {
                                        _query = '';
                                        _chip = InternshipChip.all;
                                      });
                                    },
                                    child: const Text(
                                      'Clear filters',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          return InternshipList(items: items);
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Keeps loading/empty/error content pull-to-refreshable.
class _Scrollable extends StatelessWidget {
  const _Scrollable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [child],
  );
}
