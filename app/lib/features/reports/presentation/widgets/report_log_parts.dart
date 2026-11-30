import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import '../../../placements/domain/entities/placement.dart';
import 'report_view_models.dart';
import 'reports_tokens.dart';

class ReportStudentAvatar extends StatelessWidget {
  const ReportStudentAvatar({
    super.key,
    required this.placement,
    required this.size,
  });

  final Placement placement;
  final double size;

  @override
  Widget build(BuildContext context) {
    final g = placement.studentGender.toLowerCase();
    final fallback = Image.asset(
      g.startsWith('f') ? kRpAvatarFemale : kRpAvatarMale,
      width: size,
      height: size,
      fit: BoxFit.cover,
    );
    final url = placement.student.avatarUrl;
    return ClipOval(
      child: url == null || !url.startsWith('http')
          ? fallback
          : Image.network(
              url,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}

class LogStatusChip extends StatelessWidget {
  const LogStatusChip({super.key, required this.state});

  final LogState state;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, String label, Widget lead) = switch (state) {
      LogState.pending => (
        kRpWarnChip,
        kRpWarnInk,
        'Pending Signature',
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: kRpWarnDot,
            shape: BoxShape.circle,
          ),
        ),
      ),
      LogState.approved => (
        kRpSuccessContainer,
        kRpSuccess,
        'Approved',
        const FigmaIcon(
          '$kRpAsset/approved_badge.svg',
          width: 12.833,
          height: 12.25,
        ),
      ),
      LogState.rejected => (
        kRpErrorContainer,
        kRpError,
        'Changes Requested',
        const Icon(Icons.undo_rounded, size: 14, color: kRpError),
      ),
    };
    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.all(Radius.circular(9999)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          lead,
          const SizedBox(width: 4),
          Text(label, style: rpText(11, FontWeight.w500, fg, lh: 14)),
        ],
      ),
    );
  }
}
