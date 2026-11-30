import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'take_attendance_tokens.dart';

/// "Students x/y" counter with the "Mark all present" action.
class TakeAttendanceChecklistHeader extends StatelessWidget {
  const TakeAttendanceChecklistHeader({
    super.key,
    required this.present,
    required this.total,
    required this.onMarkAllPresent,
  });

  final int present;
  final int total;

  /// Null disables the button (while saving).
  final VoidCallback? onMarkAllPresent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Students ',
                    style: taText(16, FontWeight.w600, taInk),
                  ),
                  TextSpan(
                    text: '$present/$total',
                    style: taText(14, FontWeight.w600, AppColors.primary),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton.icon(
            onPressed: onMarkAllPresent,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            icon: const Icon(Icons.done_all_rounded, size: 18),
            label: const Text(
              'Mark all present',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
