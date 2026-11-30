import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/components/components.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/interview.dart';
import '../../domain/entities/offer.dart';
import 'application_details_header.dart';
import 'application_details_model.dart';
import 'application_stage_card.dart';
import 'application_stage_tile.dart';

const _asset = 'assets/figma/application_details';

/// Content of the details screen once the application is loaded: job row,
/// stepper, current / next stage cards, offer card and footer links.
class ApplicationDetailsBody extends StatelessWidget {
  const ApplicationDetailsBody({
    super.key,
    required this.app,
    required this.interviews,
    required this.offers,
    required this.busy,
    required this.onConfirmInterview,
    required this.onRespondToOffer,
    required this.onWithdraw,
  });

  final Application app;
  final List<Interview> interviews;
  final List<Offer> offers;

  /// Another action is running: action buttons are disabled.
  final bool busy;
  final void Function(Interview interview) onConfirmInterview;
  final void Function(Offer offer, {required bool accept}) onRespondToOffer;
  final void Function(Application app) onWithdraw;

  @override
  Widget build(BuildContext context) {
    final model = ApplicationDetailsModel.from(app, interviews, offers);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 19),
        ApplicationJobRow(
          title: app.title.isEmpty ? 'Internship application' : app.title,
          company: app.companyName,
        ),
        const SizedBox(height: 37),
        StepIndicator(
          labels: ['Application', 'Assessment', 'Interview', model.resultLabel],
          reached: model.reached,
        ),
        const SizedBox(height: 37),
        StageCard(
          header: 'Current Stage',
          tile: _currentTile(context, app, model),
        ),
        if (model.next != null) ...[
          const SizedBox(height: 22),
          StageCard(header: 'Next Stage', tile: _nextTile(model)),
        ],
        if (model.offer != null) ...[
          const SizedBox(height: 22),
          _offerCard(model.offer!),
        ],
        const SizedBox(height: 40),
        Center(child: _ReturnLink(onTap: () => context.go(Routes.studentHome))),
        if (!app.isCompleted) ...[
          const SizedBox(height: 12),
          Center(
            // TextButton kept (style on the child Text) so the screen's pinned
            // line height is inherited; AppTextButton's textStyle would not.
            child: TextButton(
              onPressed: busy ? null : () => onWithdraw(app),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                foregroundColor: AppColors.danger,
              ),
              child: const Text(
                'Withdraw application',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  StageTile _currentTile(
    BuildContext context,
    Application app,
    ApplicationDetailsModel m,
  ) {
    switch (app.stage) {
      case ApplicationStage.application:
        return StageTile(
          kind: StageTileKind.done,
          title: 'Application',
          subtitle: app.createdAt == null
              ? 'Submitted'
              : 'Submitted on ${Fmt.date(app.createdAt)}',
        );
      case ApplicationStage.assessment:
        if (m.assessmentDone) {
          return StageTile(
            kind: StageTileKind.done,
            title: 'Assessment',
            subtitle: app.examCompletedAt == null
                ? 'Completed'
                : 'Completed on ${Fmt.date(app.examCompletedAt)}',
          );
        }
        final examId = app.examId;
        return StageTile(
          kind: StageTileKind.pending,
          icon: StageBadgeIcon.file,
          title: 'Assessment',
          subtitle: 'Pending',
          action: examId == null || examId.isEmpty
              ? null
              : StageTileAction(
                  'Open exam',
                  () => context.push(Routes.exam(examId)),
                ),
        );
      case ApplicationStage.interview:
        return _interviewTile(m, current: true);
      case ApplicationStage.result:
        return switch (app.bucket) {
          ApplicationBucket.rejected => StageTile(
            kind: StageTileKind.rejected,
            title: 'Result',
            subtitle: app.updatedAt == null
                ? 'Not selected'
                : 'Not selected · ${Fmt.date(app.updatedAt)}',
          ),
          ApplicationBucket.withdrawn => StageTile(
            kind: StageTileKind.withdrawn,
            title: 'Withdrawn',
            subtitle: app.updatedAt == null
                ? 'Application withdrawn'
                : 'Withdrawn on ${Fmt.date(app.updatedAt)}',
          ),
          _ => StageTile(
            kind: StageTileKind.done,
            title: 'Result',
            subtitle: app.updatedAt == null
                ? 'Accepted'
                : 'Accepted on ${Fmt.date(app.updatedAt)}',
          ),
        };
    }
  }

  StageTile _interviewTile(ApplicationDetailsModel m, {required bool current}) {
    final at = m.interviewAt;
    final iv = m.interview;
    final confirmed = iv != null && isConfirmedInterview(iv);
    final canConfirm = iv != null && !confirmed && isOpenInterview(iv);
    final subtitle = at == null
        ? 'Date to be announced'
        : 'Scheduled for ${Fmt.date(at)}${confirmed && current ? ' · Confirmed' : ''}';
    return StageTile(
      kind: current ? StageTileKind.pending : StageTileKind.next,
      icon: StageBadgeIcon.desktop,
      title: 'Interview',
      subtitle: subtitle,
      // Stays visible (greyed) while another action is running.
      action: canConfirm
          ? StageTileAction(
              'Confirm',
              busy ? null : () => onConfirmInterview(iv),
            )
          : null,
    );
  }

  StageTile _nextTile(ApplicationDetailsModel m) {
    switch (m.next!) {
      case ApplicationStage.assessment:
        return const StageTile(
          kind: StageTileKind.next,
          icon: StageBadgeIcon.file,
          title: 'Assessment',
          subtitle: 'Date to be announced',
        );
      case ApplicationStage.interview:
        return _interviewTile(m, current: false);
      case ApplicationStage.result:
        return const StageTile(
          kind: StageTileKind.next,
          icon: StageBadgeIcon.check,
          title: 'Result',
          subtitle: 'Awaiting decision',
        );
      case ApplicationStage.application:
        return const StageTile(
          kind: StageTileKind.next,
          icon: StageBadgeIcon.file,
          title: 'Application',
          subtitle: '',
        );
    }
  }

  Widget _offerCard(Offer offer) {
    final s = offer.status.toLowerCase();
    final accepted = s.contains('accept');
    final declined = s.contains('declin') || s.contains('reject');
    final subtitle = accepted
        ? 'Offer accepted'
        : declined
        ? 'Offer declined'
        : offer.expiresAt == null
        ? 'Awaiting your response'
        : 'Respond by ${Fmt.date(offer.expiresAt)}';
    return StageCard(
      header: 'Your Offer',
      tile: StageTile(
        kind: accepted
            ? StageTileKind.done
            : (declined ? StageTileKind.withdrawn : StageTileKind.next),
        icon: StageBadgeIcon.check,
        title: 'Internship offer',
        subtitle: subtitle,
      ),
      footer: offer.isPending
          ? Row(
              children: [
                Expanded(
                  child: _OfferButton(
                    label: 'Decline',
                    filled: false,
                    onTap: busy
                        ? null
                        : () => onRespondToOffer(offer, accept: false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _OfferButton(
                    label: 'Accept',
                    filled: true,
                    onTap: busy
                        ? null
                        : () => onRespondToOffer(offer, accept: true),
                  ),
                ),
              ],
            )
          : null,
    );
  }
}

class _OfferButton extends StatelessWidget {
  const _OfferButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback? onTap;

  // The filled button is the shared AppPrimaryButton. The outlined one stays a
  // raw OutlinedButton: AppOutlinedButton (Material + InkWell border) differs
  // by ~170 anti-aliased border pixels in the application_details_offer golden.
  @override
  Widget build(BuildContext context) => filled
      ? AppPrimaryButton(
          label: label,
          onPressed: onTap,
          height: 40,
          radius: 20,
          fontSize: 14,
          expand: false,
          borderColor: null,
          lineHeight: null,
        )
      : SizedBox(
          height: 40,
          child: OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        );
}

class _ReturnLink extends StatelessWidget {
  const _ReturnLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FigmaIcon('$_asset/arrow_left_link.svg', width: 24, height: 24),
        Text(
          'Return to home page',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ],
    ),
  );
}
