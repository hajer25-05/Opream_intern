import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../applications/presentation/providers/applications_providers.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../widgets/identity_card.dart';
import '../widgets/offers_section.dart';
import '../widgets/profile_tiles.dart';
import '../widgets/threads_section.dart';

// Not in Figma — built in the app's visual language (see student_home /
// applications specs): white page, Inter, #1D4DA1, 20-radius outlined cards.

const _sectionTitle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  color: AppColors.textDark,
);

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, this.now});

  /// Clock for offer deadlines (tests pin it); defaults to the wall clock.
  final DateTime Function()? now;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(myOffersProvider);
    ref.invalidate(threadsProvider);
    ref.invalidate(notificationsProvider);
    ref.invalidate(notificationsUnreadTotalProvider);
    try {
      await Future.wait([
        ref.read(myOffersProvider.future),
        ref.read(threadsProvider.future),
      ]);
    } catch (_) {
      // Errors are rendered by the sections themselves.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsetsDirectional.fromSTEB(16, 13, 16, 24),
            children: [
              const Text(
                'Profile',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              if (user != null) IdentityCard(user: user),
              const SizedBox(height: 24),
              const Text('My Offers', style: _sectionTitle),
              const SizedBox(height: 10),
              OffersSection(now: now ?? DateTime.now),
              const SizedBox(height: 24),
              const NotificationsTile(),
              const SizedBox(height: 12),
              const AttendanceTile(),
              const SizedBox(height: 24),
              const Text('Messages', style: _sectionTitle),
              const SizedBox(height: 10),
              const ThreadsSection(),
              const SizedBox(height: 24),
              const LogoutTile(),
            ],
          ),
        ),
      ),
    );
  }
}
