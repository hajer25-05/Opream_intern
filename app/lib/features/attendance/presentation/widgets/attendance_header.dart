import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/figma_icon.dart';
import 'student_attendance_common.dart';

class AttendanceHeader extends StatelessWidget {
  const AttendanceHeader({super.key, this.subtitle});

  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InkResponse(
              radius: 22,
              onTap: () => context.canPop()
                  ? context.pop()
                  : context.go(Routes.studentHome),
              child: const Padding(
                padding: EdgeInsets.all(2),
                child: FigmaIcon(kBackArrow, width: 24, height: 24),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Attendance',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
        if (subtitle != null && subtitle!.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 38, top: 2),
            child: Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: kAttSecondary),
            ),
          ),
      ],
    ),
  );
}
