import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import 'attendance_primitives.dart';
import 'student_attendance_common.dart';

class AttendanceNoSessionToday extends StatelessWidget {
  const AttendanceNoSessionToday({super.key});

  @override
  Widget build(BuildContext context) => const AttBordered(
    child: Row(
      children: [
        _IconBubble(icon: Icons.event_busy_rounded),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            'No sessions scheduled today. Enjoy the break!',
            style: TextStyle(fontSize: 14, color: kAttMuted),
          ),
        ),
      ],
    ),
  );
}

class _IconBubble extends StatelessWidget {
  const _IconBubble({required this.icon, this.size = 40});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(color: kAttChipBg, shape: BoxShape.circle),
    child: Icon(icon, size: size * 0.5, color: kAttPrimary),
  );
}

class AttendanceNoPlacement extends StatelessWidget {
  const AttendanceNoPlacement({super.key});

  @override
  Widget build(BuildContext context) => AttScroll(
    children: [
      const SizedBox(height: 48),
      const Center(
        child: _IconBubble(icon: Icons.event_available_rounded, size: 104),
      ),
      const SizedBox(height: 24),
      const Text(
        'Attendance opens once your internship starts.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 20,
          height: 1.3,
          fontWeight: FontWeight.w700,
          color: kAttInk,
        ),
      ),
      const SizedBox(height: 10),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          "When you're placed with a company, your training sessions, QR check-ins and attendance rate will "
          'show up here.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, height: 1.45, color: kAttMuted),
        ),
      ),
      const SizedBox(height: 28),
      AttPrimaryButton(
        label: 'Browse internships',
        icon: Icons.search_rounded,
        onPressed: () => context.go(Routes.studentInternships),
      ),
      const SizedBox(height: 8),
      Center(
        child: TextButton(
          onPressed: () => context.go(Routes.studentApplications),
          style: TextButton.styleFrom(foregroundColor: kAttPrimary),
          child: const Text(
            'View my applications',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    ],
  );
}
