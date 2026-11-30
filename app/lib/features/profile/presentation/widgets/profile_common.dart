import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/components/components.dart';

const kProfileMuted = Color(0x755B5454); // card date grey

/// White bordered card drawn as a box decoration (its border insets the content
/// by 1 px). AppCard draws the same card with a shape border, whose corner
/// antialiasing differs by a few pixels, so these three cards keep this to
/// stay golden-identical; tappable cards use AppCard.
BoxDecoration profileCardDecoration() => BoxDecoration(
  color: Colors.white,
  border: Border.all(color: const Color(0x4F1D4DA1)),
  // rgba(29,77,161,0.31)
  borderRadius: BorderRadius.circular(20),
);

/// Chip as in student_home ("Full time" / "In Progress"): 30% fill, 50% border.
/// A [StatusPill] at natural width (18 px tall, label may ellipsize).
Widget profilePill(String label, {Color color = AppColors.primary}) =>
    StatusPill(
      label: label,
      fillColor: color.withValues(alpha: 0.30),
      borderColor: color.withValues(alpha: 0.50),
      textColor: color,
      height: 18,
      minWidth: 0,
      radius: 20,
      fontSize: 10,
      fontWeight: FontWeight.w600,
      lineHeight: 1.6,
      centered: false,
    );

class ProfileCountBadge extends StatelessWidget {
  const ProfileCountBadge(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 20),
    height: 20,
    padding: const EdgeInsets.symmetric(horizontal: 6),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      count > 99 ? '99+' : '$count',
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        height: 1.0,
      ),
    ),
  );
}

class ProfileEmptyCard extends StatelessWidget {
  const ProfileEmptyCard({
    super.key,
    required this.icon,
    required this.message,
  });

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    decoration: profileCardDecoration(),
    child: Row(
      children: [
        Icon(icon, size: 22, color: AppColors.primaryA50),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}
