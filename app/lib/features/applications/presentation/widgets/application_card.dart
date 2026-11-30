import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/components/components.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../domain/entities/application.dart';

const double _lh = 1.21;

/// One row of the My Applications list: category badge, title, company,
/// status pill and created date.
class ApplicationCard extends StatelessWidget {
  const ApplicationCard({super.key, required this.app});

  final Application app;

  static const _radius = BorderRadius.all(Radius.circular(20));

  @override
  Widget build(BuildContext context) {
    final title = app.title.isNotEmpty
        ? app.title
        : (app.trackTitle ?? 'Internship');
    // Use the track as the second line only if the title did not already.
    final company = app.companyName.isNotEmpty
        ? app.companyName
        : (app.title.isNotEmpty ? (app.trackTitle ?? '') : '');
    final date = Fmt.cardDate(app.createdAt);
    return Material(
      color: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: _radius,
        side: BorderSide(color: AppColors.primaryA35),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.application(app.id)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 116),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(15, 16, 12, 32),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryA35,
                        shape: BoxShape.circle,
                      ),
                      child: FigmaIcon(_badgeIcon(app), width: 24, height: 24),
                    ),
                    // Badge right edge 45 -> text column at card-x 74.
                    const SizedBox(width: 29),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title box top 22, company 39, pill 59 (card-rel).
                          const SizedBox(height: 6),
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              height: _lh,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (company.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              company,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                height: _lh,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 5),
                          Padding(
                            // Pill x 81 = text column 74 + 7.
                            padding: const EdgeInsetsDirectional.only(start: 7),
                            child: _statusPill(app.bucket),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (date.isNotEmpty)
                // Centre-anchored at card-x 312.5 (= 45.5 from the right edge).
                PositionedDirectional(
                  end: 0,
                  width: 91,
                  bottom: 9,
                  child: Text(
                    date,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      height: _lh,
                      fontWeight: FontWeight.w400,
                      color: Color(0x785B5454),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// No category field exists in the API: pick the badge glyph from whole
  /// words of the opportunity title / track, with the same keywords and order
  /// as `_categoryIcon` in the internships list (so both screens agree).
  static String _badgeIcon(Application a) {
    final text = '${a.title} ${a.trackTitle ?? ''}'.toLowerCase();
    final words = text
        .split(RegExp(r'[^a-z0-9]+'))
        .where((w) => w.isNotEmpty)
        .toSet();
    bool any(List<String> keys) => keys.any(words.contains);
    if (any(['marketing', 'sales'])) {
      return 'assets/figma/internships_list/cat_marketing.svg';
    }
    if (any(['ui', 'ux', 'design', 'designer'])) {
      return 'assets/figma/applications/edit_pencil.svg';
    }
    if (any(['data', 'analysis', 'analytics', 'analyst'])) {
      return 'assets/figma/applications/calendar.svg';
    }
    if (any(['backend', 'api', 'software', 'code'])) {
      return 'assets/figma/internships_list/cat_code.svg';
    }
    return 'assets/figma/applications/file_dock.svg'; // frontend / web / mobile / default
  }

  /// 87 x 16 as designed; grows horizontally for longer labels. The 1 px
  /// inside stroke does not inset the label (StatusPill `insideStroke`).
  static Widget _statusPill(ApplicationBucket b) {
    Widget pill(String label, Color fill, Color border, Color text) =>
        StatusPill(
          label: label,
          fillColor: fill,
          borderColor: border,
          textColor: text,
          insideStroke: true,
          lineHeight: _lh,
        );
    return switch (b) {
      ApplicationBucket.inProgress => pill(
        'In Progress',
        const Color(0x4F1D4DA1),
        const Color(0x611D4DA1),
        AppColors.primary,
      ),
      ApplicationBucket.pending => pill(
        'Pending',
        const Color(0x80F59E0B),
        AppColors.warning,
        AppColors.warning,
      ),
      ApplicationBucket.rejected => pill(
        'Rejected',
        const Color(0x80DB2626),
        AppColors.danger,
        AppColors.danger,
      ),
      // Not designed: same pattern with the success / secondary colours.
      ApplicationBucket.accepted => pill(
        'Accepted',
        AppColors.successA50,
        AppColors.success,
        AppColors.success,
      ),
      ApplicationBucket.withdrawn => pill(
        'Withdrawn',
        const Color(0x805B5454),
        AppColors.textSecondary,
        AppColors.textSecondary,
      ),
    };
  }
}
