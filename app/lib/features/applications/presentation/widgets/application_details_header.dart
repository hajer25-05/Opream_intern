import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../../shared/widgets/figma_icon.dart';

const _asset = 'assets/figma/application_details';

/// Kept local instead of the shared `BackHeader`: BackHeader forces a fixed
/// SizedBox height, while this Row sizes to the title's intrinsic line height
/// (24 * 1.21 under the screen's pinned DefaultTextStyle). Every tried fixed
/// height (24, 29, 29.04, 34.32) shifts the content below by a sub-pixel and
/// breaks the application_details goldens.
class ApplicationDetailsHeader extends StatelessWidget {
  const ApplicationDetailsHeader({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
    child: Row(
      children: [
        Semantics(
          button: true,
          label: 'Back',
          child: InkResponse(
            onTap: onBack,
            radius: 20,
            child: const FigmaIcon(
              '$_asset/back_arrow.svg',
              width: 24,
              height: 24,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            'Application Details',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

class ApplicationNotFound extends StatelessWidget {
  const ApplicationNotFound({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const EmptyState(
        message: 'Application not found',
        icon: Icons.search_off_rounded,
      ),
      // Kept as a TextButton with the style on the child Text so it inherits
      // the screen's pinned line height (AppTextButton's textStyle would not).
      TextButton(
        onPressed: onBack,
        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
        child: const Text(
          'Back to applications',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}

class ApplicationJobRow extends StatelessWidget {
  const ApplicationJobRow({
    super.key,
    required this.title,
    required this.company,
  });

  final String title;
  final String company;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 19, end: 16),
    child: Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            color: AppColors.primaryA35,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const FigmaIcon(
            '$_asset/file_dock.svg',
            width: 24,
            height: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              if (company.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  company,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}
