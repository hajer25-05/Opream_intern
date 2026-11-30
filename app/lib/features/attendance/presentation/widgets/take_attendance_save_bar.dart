import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'take_attendance_tokens.dart';

class TakeAttendanceSaveBar extends StatelessWidget {
  const TakeAttendanceSaveBar({
    super.key,
    required this.changes,
    required this.saving,
    required this.done,
    required this.total,
    required this.onSave,
  });

  final int changes;
  final bool saving;
  final int done;
  final int total;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final label = saving
        ? 'Saving $done / $total…'
        : changes == 0
        ? 'Save attendance'
        : 'Save attendance ($changes change${changes == 1 ? '' : 's'})';
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: taGrey2)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: SizedBox(
        height: 53,
        width: double.infinity,
        child: FilledButton(
          onPressed: saving || changes == 0 ? null : onSave,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: saving
                ? AppColors.primary.withValues(alpha: 0.7)
                : taGrey1,
            disabledForegroundColor: saving ? Colors.white : taMuted,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (saving)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                      value: total == 0 ? null : done / total,
                    ),
                  ),
                )
              else
                const Padding(
                  padding: EdgeInsetsDirectional.only(end: 8),
                  child: Icon(Icons.save_outlined, size: 20),
                ),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
