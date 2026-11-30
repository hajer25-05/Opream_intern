import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/application.dart';
import '../../domain/entities/interview.dart';
import '../../domain/entities/offer.dart';
import '../../di/applications_di.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../../shared/widgets/feedback.dart';
import '../providers/applications_providers.dart';
import '../widgets/application_details_body.dart';
import '../widgets/application_details_header.dart';

/// Application details: stepper + current / next stage cards (Figma 54:1044).
class ApplicationDetailsScreen extends ConsumerStatefulWidget {
  const ApplicationDetailsScreen({super.key, required this.applicationId});

  final String applicationId;

  @override
  ConsumerState<ApplicationDetailsScreen> createState() =>
      _ApplicationDetailsScreenState();
}

class _ApplicationDetailsScreenState
    extends ConsumerState<ApplicationDetailsScreen> {
  bool _busy = false;

  Future<void> _run(
    Future<void> Function() action,
    String success,
    VoidCallback onSuccess,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await runAction(context, action, success: success);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) onSuccess();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.studentApplications);
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(myApplicationsProvider);
    ref.invalidate(myInterviewsProvider);
    ref.invalidate(myOffersProvider);
    try {
      await ref.read(applicationProvider(widget.applicationId).future);
    } catch (_) {}
  }

  // ---------------------------------------------------------------- actions

  Future<void> _confirmInterview(Interview interview) async {
    final when = interview.scheduledAt == null
        ? ''
        : ' on ${Fmt.date(interview.scheduledAt)} at ${Fmt.timeShort(interview.scheduledAt)}';
    final ok = await confirmDialog(
      context,
      title: 'Confirm interview',
      message: 'Confirm that you will attend the interview$when?',
      confirm: 'Confirm',
    );
    if (!ok || !mounted) return;
    final confirm = ref.read(confirmInterviewProvider);
    await _run(
      () => confirm(interview.id),
      'Interview confirmed',
      () => ref.invalidate(myInterviewsProvider),
    );
  }

  Future<void> _respondToOffer(Offer offer, {required bool accept}) async {
    final ok = await confirmDialog(
      context,
      title: accept ? 'Accept offer' : 'Decline offer',
      message: accept
          ? 'Accept this internship offer? Other pending applications may be withdrawn.'
          : 'Decline this internship offer? This cannot be undone.',
      confirm: accept ? 'Accept' : 'Decline',
      destructive: !accept,
    );
    if (!ok || !mounted) return;
    final Future<void> Function(String) respond = accept
        ? ref.read(acceptOfferProvider).call
        : ref.read(declineOfferProvider).call;
    await _run(
      () => respond(offer.id),
      accept ? 'Offer accepted' : 'Offer declined',
      () {
        ref.invalidate(myOffersProvider);
        ref.invalidate(myApplicationsProvider);
      },
    );
  }

  Future<void> _withdraw(Application app) async {
    final ok = await confirmDialog(
      context,
      title: 'Withdraw application',
      message:
          'Withdraw your application${app.title.isEmpty ? '' : ' for ${app.title}'}? This cannot be undone.',
      confirm: 'Withdraw',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final withdraw = ref.read(withdrawApplicationProvider);
    await _run(
      () => withdraw(app.id),
      'Application withdrawn',
      () => ref.invalidate(myApplicationsProvider),
    );
  }

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(applicationProvider(widget.applicationId));
    final interviews =
        ref.watch(myInterviewsProvider).value ?? const <Interview>[];
    final offers = ref.watch(myOffersProvider).value ?? const <Offer>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        // Figma's "normal" Inter line height is ~1.21; the bundled Inter
        // font reports taller metrics, so pin it to match the design.
        child: DefaultTextStyle.merge(
          style: const TextStyle(
            height: 1.21,
            leadingDistribution: TextLeadingDistribution.even,
          ),
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 15),
                  ApplicationDetailsHeader(onBack: _back),
                  // A missing application (StateError from applicationProvider)
                  // can't be fixed by retrying, so show a dedicated state.
                  if (async.hasError && async.error is StateError)
                    ApplicationNotFound(
                      onBack: () => context.go(Routes.studentApplications),
                    )
                  else
                    AsyncView<Application>(
                      value: async,
                      onRetry: () => ref.invalidate(myApplicationsProvider),
                      data: (app) => ApplicationDetailsBody(
                        app: app,
                        interviews: interviews,
                        offers: offers,
                        busy: _busy,
                        onConfirmInterview: _confirmInterview,
                        onRespondToOffer: (o, {required accept}) =>
                            _respondToOffer(o, accept: accept),
                        onWithdraw: _withdraw,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
