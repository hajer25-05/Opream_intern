import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../auth/domain/entities/app_user.dart';
import 'profile_common.dart';

class IdentityCard extends StatelessWidget {
  const IdentityCard({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    String orDash(String? v) =>
        (v == null || v.trim().isEmpty) ? 'Not provided' : v;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      decoration: profileCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppAvatar(
                url: user.avatarUrl,
                initials: user.initials,
                size: 56,
                background: AppColors.primaryA30,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    profilePill(
                      user.role == UserRole.mentor ? 'Mentor' : 'Student',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: AppColors.primaryA15),
          _InfoRow(
            icon: Icons.mail_outline_rounded,
            label: 'Academic email',
            value: orDash(user.email),
          ),
          _InfoRow(
            icon: Icons.badge_outlined,
            label: 'University ID',
            value: orDash(user.universityId),
          ),
          _InfoRow(
            icon: Icons.school_outlined,
            label: 'Department',
            value: orDash(user.department),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}
