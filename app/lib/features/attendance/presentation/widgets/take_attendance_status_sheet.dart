import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/attendance_roster_entry.dart';
import 'take_attendance_tokens.dart';

class TakeAttendanceStatusSheet extends StatelessWidget {
  const TakeAttendanceStatusSheet({
    super.key,
    required this.name,
    required this.current,
    required this.original,
  });

  final String name;
  final AttendanceMark current;
  final AttendanceMark original;

  @override
  Widget build(BuildContext context) {
    const options = [
      AttendanceMark.present,
      AttendanceMark.late,
      AttendanceMark.absent,
      AttendanceMark.excused,
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mark $name as', style: taText(18, FontWeight.w600, taInk)),
            const SizedBox(height: 4),
            Text(
              'Changes are saved when you tap "Save attendance".',
              style: taText(13, FontWeight.w400, taMuted),
            ),
            const SizedBox(height: 12),
            for (final m in options)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: m == current ? taGrey3 : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: m == current ? AppColors.primary : taGrey1,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.pop(context, m),
                    child: SizedBox(
                      height: 48,
                      child: Row(
                        children: [
                          const SizedBox(width: 14),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: m.palette.dot,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              m.label,
                              style: taText(15, FontWeight.w600, taInk),
                            ),
                          ),
                          if (m == current)
                            const Icon(
                              Icons.check_rounded,
                              size: 20,
                              color: AppColors.primary,
                            ),
                          const SizedBox(width: 14),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (current != original)
              TextButton(
                onPressed: () => Navigator.pop(context, original),
                child: Text(
                  'Undo change (${original.label})',
                  style: taText(14, FontWeight.w600, AppColors.primary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
