import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../applications/domain/entities/application.dart';
import '../../../applications/presentation/providers/applications_providers.dart';
import '../../di/internships_di.dart';
import '../../domain/entities/opportunity.dart';
import '../providers/internships_providers.dart';
import '../widgets/internship_apply_button.dart';
import '../widgets/internship_detail_body.dart';
import '../widgets/track_picker_sheet.dart';

/// Internship (opportunity) detail — Figma frame 42:658.
class InternshipDetailScreen extends ConsumerStatefulWidget {
  const InternshipDetailScreen({super.key, required this.opportunityId});

  final String opportunityId;

  @override
  ConsumerState<InternshipDetailScreen> createState() =>
      _InternshipDetailScreenState();
}

class _InternshipDetailScreenState
    extends ConsumerState<InternshipDetailScreen> {
  bool _applying = false;
  bool _justApplied = false;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.studentInternships);
    }
  }

  Future<void> _apply(Opportunity opp) async {
    String? trackId;
    if (opp.tracks.length > 1) {
      trackId = await showTrackPickerSheet(context, opp.tracks);
      if (trackId == null || !mounted) return;
    } else if (opp.tracks.length == 1) {
      // A single full track is caught by _noSeatsLeft before we get here.
      trackId = opp.tracks.first.id;
    }
    setState(() => _applying = true);
    final ok = await runAction(
      context,
      () => ref.read(applyToOpportunityProvider)(opp.id, trackId: trackId),
      success: 'Application submitted',
    );
    if (!mounted) return;
    if (ok) ref.invalidate(myApplicationsProvider);
    setState(() {
      _applying = false;
      _justApplied = ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.opportunityId;
    final value = ref.watch(opportunityProvider(id));
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AsyncView<Opportunity>(
          value: value,
          onRetry: () => ref.invalidate(opportunityProvider(id)),
          data: (opp) => Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async {
                    ref.invalidate(opportunityProvider(id));
                    ref.invalidate(myApplicationsProvider);
                    await ref.read(opportunityProvider(id).future);
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      28,
                      16,
                      0,
                    ),
                    child: InternshipDetailBody(opp: opp, onBack: _back),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 29, 16, 8),
                child: _buildButton(opp),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton(Opportunity opp) {
    // Watch first so the (autoDispose) list stays alive and refetches when
    // it is invalidated after applying.
    final appsValue = ref.watch(myApplicationsProvider);
    if (_applying) return const InternshipApplyButton(busy: true);
    if (_justApplied) return const InternshipApplyButton(label: 'Applied');

    // Until we know whether the student already applied, don't offer Apply
    // (avoids a duplicate apply). If the list fails to load, Apply stays
    // enabled and the API's own error (e.g. "already applied") is surfaced
    // by runAction's error snackbar.
    if (!appsValue.hasValue && !appsValue.hasError)
      return const InternshipApplyButton(busy: true);
    final apps = appsValue.value ?? const <Application>[];
    final existing = apps.where(
      (a) => a.opportunityId == opp.id || a.opportunity?.id == opp.id,
    );
    if (existing.isNotEmpty) {
      final appId = existing.first.id;
      return InternshipApplyButton(
        label: 'View Application',
        onPressed: () => context.push(Routes.application(appId)),
      );
    }
    if (_isClosed(opp))
      return const InternshipApplyButton(label: 'Applications closed');
    if (_noSeatsLeft(opp))
      return const InternshipApplyButton(label: 'No seats left');
    return InternshipApplyButton(
      label: 'Apply Now',
      onPressed: () => _apply(opp),
    );
  }

  /// True when the opportunity has tracks and every one of them is full.
  static bool _noSeatsLeft(Opportunity opp) =>
      opp.tracks.isNotEmpty &&
      opp.tracks.every((t) => t.seatsLeft != null && t.seatsLeft! <= 0);

  static bool _isClosed(Opportunity opp) {
    final s = opp.status.toLowerCase();
    if (s.contains('close') ||
        s.contains('archiv') ||
        s.contains('draft') ||
        s.contains('cancel')) {
      return true;
    }
    final deadline = opp.deadline;
    if (deadline != null) {
      final endOfDay = DateTime(
        deadline.year,
        deadline.month,
        deadline.day,
      ).add(const Duration(days: 1));
      if (DateTime.now().isAfter(endOfDay)) return true;
    }
    return false;
  }
}
