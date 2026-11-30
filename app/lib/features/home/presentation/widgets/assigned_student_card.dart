import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../placements/domain/entities/placement.dart';
import 'mentor_home_style.dart';

/// 358x63 card, no fill (white = same pixels), 1 px inside stroke, radius 20.
/// Children sit at their Figma offsets; the bar, labels and chevron pin to
/// the end edge so the card flexes with the width.
class AssignedStudentCard extends StatelessWidget {
  const AssignedStudentCard({
    super.key,
    required this.placement,
    required this.index,
  });

  final Placement placement;
  final int index;

  @override
  Widget build(BuildContext context) {
    final s = placement.student;
    final department = [s.department, placement.track, placement.companyName]
        .whereType<String>()
        .firstWhere((v) => v.trim().isNotEmpty, orElse: () => '');
    final rate = placement.attendanceRate;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: kMhCardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.mentorStudent(placement.id)),
        child: SizedBox(
          height: 63,
          child: Stack(
            children: [
              PositionedDirectional(
                start: 23,
                top: 14,
                child: _StudentAvatar(url: s.avatarUrl, female: index.isOdd),
              ),
              PositionedDirectional(
                start: 75,
                end: 88,
                top: 7,
                child: Text(
                  s.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: kMhCardName,
                ),
              ),
              PositionedDirectional(
                start: 75,
                end: 88,
                top: 25,
                child: Text(
                  department,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: kMhSmall,
                ),
              ),
              const PositionedDirectional(
                end: 29,
                top: 12,
                child: Text('attendance', style: kMhSmall),
              ),
              // Track: 210 wide at 358 (74 in from both edges), fully rounded.
              PositionedDirectional(
                start: 74,
                end: 74,
                top: 47,
                child: _AttendanceBar(value: (rate ?? 0).clamp(0, 100) / 100),
              ),
              // Starts 7 px after the bar end (rel 291 at 358).
              PositionedDirectional(
                end: 37,
                top: 41,
                width: 30,
                child: Text(
                  Fmt.percent(rate),
                  maxLines: 1,
                  softWrap: false,
                  style: kMhSmall,
                ),
              ),
              const PositionedDirectional(end: 5, top: 19, child: _Chevron()),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudentAvatar extends StatelessWidget {
  const _StudentAvatar({required this.url, required this.female});

  final String? url;
  final bool female;

  static const double _size = 35;

  @override
  Widget build(BuildContext context) {
    // The 3x placeholder exports are already circle-clipped.
    final placeholder = Image.asset(
      female ? kMhAvatarFemale : kMhAvatarMale,
      width: _size,
      height: _size,
      fit: BoxFit.cover,
    );
    if (url == null || !url!.startsWith('http')) return placeholder;
    return ClipOval(
      child: Image.network(
        url!,
        width: _size,
        height: _size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }
}

class _AttendanceBar extends StatelessWidget {
  const _AttendanceBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(1));
    return SizedBox(
      height: 2,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              color: kMhProgressTrack,
              borderRadius: radius,
            ),
          ),
          FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: value,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: radius,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// `Expand_right_light` 24x24 (6x12 ink, 1 px `#1D4DA1`), mirrored in RTL.
class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Transform.flip(
      flipX: rtl,
      child: const FigmaIcon(kMhChevronAsset, width: 24, height: 24),
    );
  }
}
