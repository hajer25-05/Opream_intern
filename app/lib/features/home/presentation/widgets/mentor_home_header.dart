import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import 'mentor_home_style.dart';
import 'mentor_line_box.dart';

class MentorHomeHeader extends ConsumerWidget {
  const MentorHomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final name = user?.greetingName ?? '';
    final unread = ref.watch(unreadCountProvider);
    return Padding(
      // The bell gets a 48x48 tap target; the 12 px around the 24 px glyph is
      // taken out of the end inset (33 -> 21) and the top gap (glyph top 20).
      padding: const EdgeInsetsDirectional.only(start: 16, end: 21),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MentorLineBox(
                    fontSize: 16,
                    child: Text(
                      name.isEmpty ? 'Hello' : 'Hello, $name',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: kMhGreeting,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const MentorLineBox(
                    fontSize: 14,
                    child: Text(
                      'Support . Guide . Make an Impact',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: kMhTagline,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Semantics(
            button: true,
            label: 'Notifications',
            child: InkResponse(
              radius: 22,
              onTap: () => context.push(Routes.notifications),
              child: SizedBox.square(
                dimension: 48,
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const FigmaIcon(kMhBellAsset, width: 24, height: 24),
                        if (unread > 0)
                          const PositionedDirectional(
                            top: 3,
                            end: 4,
                            child: SizedBox(
                              width: 7,
                              height: 7,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
