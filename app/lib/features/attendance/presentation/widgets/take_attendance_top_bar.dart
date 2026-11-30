import 'package:flutter/material.dart';

import 'take_attendance_tokens.dart';

class TakeAttendanceTopBar extends StatelessWidget {
  const TakeAttendanceTopBar({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: 4,
        end: 16,
        top: 4,
        bottom: 4,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded, size: 24, color: taInk),
          ),
          const SizedBox(width: 2),
          Expanded(
            child: Text(
              'Take Attendance',
              style: taText(20, FontWeight.w700, Colors.black),
            ),
          ),
        ],
      ),
    );
  }
}
