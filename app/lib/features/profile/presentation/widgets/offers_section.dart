import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../../shared/widgets/components/components.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../applications/di/applications_di.dart';
import '../../../applications/domain/entities/offer.dart';
import '../../../applications/presentation/providers/applications_providers.dart';
import 'profile_common.dart';

class OffersSection extends ConsumerWidget {
  const OffersSection({super.key, required this.now});

  final DateTime Function() now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offers = ref.watch(myOffersProvider);
    return AsyncView<List<Offer>>(
      value: offers,
      compact: true,
      onRetry: () => ref.invalidate(myOffersProvider),
      data: (list) {
        if (list.isEmpty) {
          return const ProfileEmptyCard(
            icon: Icons.local_offer_outlined,
            message: 'No offers yet. Offers from companies will appear here.',
          );
        }
        return Column(
          children: [
            for (var i = 0; i < list.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              OfferCard(offer: list[i], now: now),
            ],
          ],
        );
      },
    );
  }
}

class OfferCard extends ConsumerWidget {
  const OfferCard({super.key, required this.offer, required this.now});

  final DateTime Function() now;
  final Offer offer;

  /// Pending offers whose deadline has already passed can no longer be answered.
  bool get _lapsed =>
      offer.isPending &&
      offer.expiresAt != null &&
      offer.expiresAt!.isBefore(now());

  (String, Color) get _status {
    final s = offer.status.toLowerCase();
    if (_lapsed) return ('Expired', AppColors.textSecondary);
    if (offer.isPending) return ('Pending', AppColors.warning);
    if (s.contains('accept')) return ('Accepted', AppColors.success);
    if (s.contains('declin') || s.contains('reject'))
      return ('Declined', AppColors.danger);
    if (s.contains('expir') || s.contains('withdr') || s.contains('revok'))
      return ('Expired', AppColors.textSecondary);
    return (_humanize(offer.status), AppColors.primary);
  }

  /// 'under_negotiation_review' -> 'Under negotiation review'.
  static String _humanize(String raw) {
    final t = raw
        .replaceAll(RegExp(r'[_\-]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .toLowerCase();
    return t.isEmpty ? 'Unknown' : t[0].toUpperCase() + t.substring(1);
  }

  /// Deadline line: only meaningful while pending ("Respond by") or once expired.
  String? _dateLine(String label) {
    final d = offer.expiresAt;
    if (d == null) return null;
    if (label == 'Expired') return 'Expired ${Fmt.cardDate(d)}';
    if (offer.isPending) return 'Respond by ${Fmt.cardDate(d)}';
    return null;
  }

  Future<void> _respond(
    BuildContext context,
    WidgetRef ref, {
    required bool accept,
  }) async {
    final name = offer.title.isEmpty ? 'this offer' : offer.title;
    final ok = await confirmDialog(
      context,
      title: accept ? 'Accept offer' : 'Decline offer',
      message: accept
          ? 'Accept $name? Your other pending offers may be withdrawn.'
          : 'Decline $name? This cannot be undone.',
      confirm: accept ? 'Accept' : 'Decline',
      destructive: !accept,
    );
    if (!ok || !context.mounted) return;
    final Future<void> Function(String) respond = accept
        ? ref.read(acceptOfferProvider).call
        : ref.read(declineOfferProvider).call;
    final done = await runAction(
      context,
      () => respond(offer.id),
      success: accept ? 'Offer accepted' : 'Offer declined',
    );
    if (done) {
      ref.invalidate(myOffersProvider);
      ref.invalidate(myApplicationsProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (label, color) = _status;
    final dateLine = _dateLine(label);
    final canRespond = offer.isPending && !_lapsed;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 14),
      decoration: profileCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(
                size: 30,
                color: AppColors.primaryA35,
                child: const FigmaIcon(
                  'assets/figma/applications/file_dock.svg',
                  width: 24,
                  height: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offer.title.isEmpty ? 'Internship offer' : offer.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (offer.companyName.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        offer.companyName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    // Pill keeps its natural width (capped so a long status
                    // can't starve the date); the date takes the rest and
                    // ellipsizes instead of overflowing on narrow screens.
                    LayoutBuilder(
                      builder: (context, c) => Row(
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: dateLine == null
                                  ? c.maxWidth
                                  : c.maxWidth * 0.55,
                            ),
                            child: profilePill(label, color: color),
                          ),
                          if (dateLine != null) ...[
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                dateLine,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: kProfileMuted,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (canRespond) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 34,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primaryA50),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () => _respond(context, ref, accept: false),
                      child: const Text('Decline'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 34,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () => _respond(context, ref, accept: true),
                      child: const Text('Accept'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
