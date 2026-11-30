import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../applications/domain/entities/application.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import 'home_card_shell.dart';
import 'home_chip.dart';
import 'home_company_logo.dart';
import 'student_home_style.dart';

class ApplicationCard extends StatelessWidget {
  const ApplicationCard({
    super.key,
    required this.application,
    required this.index,
  });

  final Application application;
  final int index;

  @override
  Widget build(BuildContext context) {
    final a = application;
    final title = a.title.isEmpty ? 'Internship application' : a.title;
    return HomeCardShell(
      label: '$title, ${a.companyName}, ${_statusLabel(a)}',
      onTap: () => context.push(Routes.application(a.id)),
      child: Stack(
        children: [
          PositionedDirectional(
            start: 15,
            top: 21,
            child: HomeCompanyLogo(
              url: a.opportunity?.companyLogoUrl,
              index: index,
            ),
          ),
          PositionedDirectional(
            start: 74,
            end: 12,
            top: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: studentHomeInter(
                    12,
                    FontWeight.w600,
                    AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                if (a.companyName.isNotEmpty)
                  Text(
                    a.companyName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: studentHomeInter(
                      12,
                      FontWeight.w600,
                      AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          PositionedDirectional(
            end: 14,
            top: 50,
            child: HomeChip(
              label: _statusLabel(a),
              style: studentHomeInter(9, FontWeight.w600, AppColors.primary),
              // Figma: 60x15, label inset 5 = 4 padding + the 1px border.
              horizontalPadding: 4,
            ),
          ),
        ],
      ),
    );
  }
}

String _statusLabel(Application a) => switch (a.bucket) {
  ApplicationBucket.inProgress => 'In Progress',
  ApplicationBucket.pending => 'Pending',
  ApplicationBucket.accepted => 'Accepted',
  ApplicationBucket.rejected => 'Rejected',
  ApplicationBucket.withdrawn => 'Withdrawn',
};
