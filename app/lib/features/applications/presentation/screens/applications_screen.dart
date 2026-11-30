import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../domain/entities/application.dart';
import '../providers/applications_providers.dart';
import '../widgets/applications_list.dart';
import '../widgets/applications_tabs.dart';

/// My Applications list — Figma frame 54:946 (exact values:
/// `design/specs/applications.exact.md`; behaviour: `applications.md`).
///
/// Fetches `GET /api/applications/mine` once and filters client-side by the
/// All / In Progress / Completed tabs.
class ApplicationsScreen extends ConsumerStatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  ConsumerState<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

/// Inter intrinsic line height (Figma `INTRINSIC_%`: 14.52 / 12, 16.94 / 14,
/// 19.36 / 16). Set explicitly because the M3 theme body style inherits 1.43.
const double _lh = 1.21;

class _ApplicationsScreenState extends ConsumerState<ApplicationsScreen> {
  ApplicationsTab _tab = ApplicationsTab.all;

  Future<void> _refresh() async {
    // Riverpod keeps the previous list while a refresh fails, so report the
    // failure with a snackbar; without data the error state is rendered.
    final hadData = ref.read(myApplicationsProvider).hasValue;
    ref.invalidate(myApplicationsProvider);
    try {
      await ref.read(myApplicationsProvider.future);
    } catch (e) {
      if (hadData && mounted) showError(context, e);
    }
  }

  void _retry() => ref.invalidate(myApplicationsProvider);

  @override
  Widget build(BuildContext context) {
    final apps = ref.watch(myApplicationsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Design status bar is 62 tall; SafeArea gives 47 -> 15 keeps parity.
            const SizedBox(height: 15),
            const Padding(
              padding: EdgeInsetsDirectional.only(start: 41, end: 16),
              child: Text(
                'Applications',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  height: _lh,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 27),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ApplicationsTabs(
                selected: _tab,
                onChanged: (t) => setState(() => _tab = t),
              ),
            ),
            const SizedBox(height: 17),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: apps.hasError && !apps.hasValue
                    // Wrapped so the error state can be pulled to refresh too.
                    ? ApplicationsScrollable(
                        child: ErrorState(
                          message: toAppException(apps.error!).message,
                          onRetry: _retry,
                        ),
                      )
                    : AsyncView<List<Application>>(
                        value: apps,
                        onRetry: _retry,
                        loading: const ApplicationsScrollable(
                          child: LoadingState(),
                        ),
                        data: (list) =>
                            ApplicationsList(items: _filter(list), tab: _tab),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Application> _filter(List<Application> list) => switch (_tab) {
    ApplicationsTab.all => list,
    ApplicationsTab.inProgress => list.where((a) => !a.isCompleted).toList(),
    ApplicationsTab.completed => list.where((a) => a.isCompleted).toList(),
  };
}
