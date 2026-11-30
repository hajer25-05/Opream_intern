import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import 'student_home_style.dart';

class StudentHomeHeader extends ConsumerWidget {
  const StudentHomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(currentUserProvider)?.greetingName ?? '';
    final unread = ref.watch(unreadCountProvider);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 33),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 9),
                Text(
                  name.isEmpty ? 'Hello' : 'Hello, $name',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: studentHomeInter(
                    16,
                    FontWeight.w600,
                    AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Keep going, your future is ahead!',
                  style: studentHomeInter(
                    14,
                    FontWeight.w400,
                    AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: unread > 0
                ? 'Notifications, $unread unread'
                : 'Notifications',
            child: InkResponse(
              onTap: () => context.push(Routes.notifications),
              radius: 22,
              child: SizedBox(
                width: 24,
                height: 24,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const FigmaIcon(
                      '$kStudentHomeAssets/bell.svg',
                      width: 24,
                      height: 24,
                    ),
                    if (unread > 0)
                      PositionedDirectional(
                        top: 1,
                        end: 2,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Search bar (read-only; opens the Internships tab which owns search)
