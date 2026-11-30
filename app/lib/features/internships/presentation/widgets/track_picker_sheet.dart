import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/opportunity.dart';

const _divider = Color(0x545B5454);

/// Picks one of several tracks. Returns its id, or null when dismissed.
Future<String?> showTrackPickerSheet(
  BuildContext context,
  List<OpportunityTrack> tracks,
) => showModalBottomSheet<String>(
  context: context,
  backgroundColor: Colors.white,
  isScrollControlled: true,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  ),
  builder: (ctx) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(ctx).height * 0.7,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: _divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Choose a track',
              style: TextStyle(
                height: 1.21,
                letterSpacing: 0,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'This internship has several tracks. Pick the one you want to apply to.',
              style: TextStyle(
                height: 1.21,
                letterSpacing: 0,
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: tracks.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _TrackTile(track: tracks[i]),
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);

class _TrackTile extends StatelessWidget {
  const _TrackTile({required this.track});

  final OpportunityTrack track;

  @override
  Widget build(BuildContext context) {
    final full = track.seatsLeft != null && track.seatsLeft! <= 0;
    final seats = track.seatsLeft != null
        ? (full
              ? 'No seats left'
              : '${track.seatsLeft} seat${track.seatsLeft == 1 ? '' : 's'} left')
        : track.seats > 0
        ? '${track.seats} seat${track.seats == 1 ? '' : 's'}'
        : null;
    return Material(
      color: full ? const Color(0x0D5B5454) : const Color(0x141D4DA1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: full ? _divider : AppColors.primaryA50),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: full ? null : () => Navigator.pop(context, track.id),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title.isEmpty ? 'Track' : track.title,
                      style: TextStyle(
                        height: 1.21,
                        letterSpacing: 0,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: full
                            ? AppColors.textSecondary
                            : AppColors.primary,
                      ),
                    ),
                    if (seats != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        seats,
                        style: const TextStyle(
                          height: 1.21,
                          letterSpacing: 0,
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: full ? _divider : AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
