import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'student_home_style.dart';

class JourneyBanner extends StatelessWidget {
  const JourneyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final line = studentHomeInter(12, FontWeight.w400, Colors.white);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 152,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                '$kStudentHomeAssets/journey_banner.png',
                fit: BoxFit.cover,
              ),
              const ColoredBox(color: AppColors.primaryA50),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: 8,
                  top: 18,
                  end: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Internship Journey',
                      style: studentHomeInter(
                        14,
                        FontWeight.w600,
                        Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('Complete your application', style: line),
                    const SizedBox(height: 4),
                    Text('and take the next step.', style: line),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Today's training (attendance entry point; only with an ACTIVE placement)
