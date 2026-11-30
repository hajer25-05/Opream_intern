import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../placements/domain/entities/placement.dart';
import '../../../placements/presentation/providers/placements_providers.dart';
import '../../domain/entities/date_window.dart';
import '../../domain/entities/training_session.dart';
import '../providers/sessions_providers.dart';
import '../utils/session_time.dart';
import '../widgets/session_actions.dart';
import '../widgets/sessions_day_body.dart';
import '../widgets/sessions_header.dart';
import '../widgets/sessions_tabs.dart';
import '../widgets/sessions_week_strip.dart';

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------
class MentorSessionsScreen extends ConsumerStatefulWidget {
  const MentorSessionsScreen({super.key});

  @override
  ConsumerState<MentorSessionsScreen> createState() =>
      _MentorSessionsScreenState();
}

class _MentorSessionsScreenState extends ConsumerState<MentorSessionsScreen> {
  late DateTime _selected;
  int _tab = 0;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    final today = msDay(ref.read(mentorSessionsClockProvider)());
    // On weekends jump to the coming Monday (the strip shows Mon–Fri).
    _selected = today.weekday > DateTime.friday
        ? DateTime(today.year, today.month, today.day + 8 - today.weekday)
        : today;
    // Keeps "Starts in N mins" fresh.
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  DateTime get _now => ref.read(mentorSessionsClockProvider)();

  DateWindow get _window => DateWindow.weekOf(_selected);

  Future<void> _onRefresh() async {
    ref.invalidate(mentorSessionsProvider(_window));
    try {
      await ref.read(mentorSessionsProvider(_window).future);
    } catch (_) {
      // Error state is rendered by AsyncView.
    }
  }

  void _shiftWeek(int weeks) => setState(
    () => _selected = DateTime(
      _selected.year,
      _selected.month,
      _selected.day + 7 * weeks,
    ),
  );

  late final SessionActions _actions = SessionActions(
    ref: ref,
    now: () => _now,
    selected: () => _selected,
    context: () => context,
    isMounted: () => mounted,
  );

  // ---- Build --------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(mentorSessionsClockProvider)();
    final user = ref.watch(currentUserProvider);
    final async = ref.watch(mentorSessionsProvider(_window));
    final placements =
        ref.watch(mentorPlacementsProvider).value ?? const <Placement>[];
    final sessions = async.value;

    final active = (sessions ?? const <TrainingSession>[])
        .where((s) => !s.isCancelled)
        .toList();
    final upcoming = active.where((s) => msIsUpcoming(s, now)).toList();
    final completed = active.where((s) => msIsCompleted(s, now)).toList();
    final officeHours = active.where((s) => s.isOfficeHours).toList();

    final location = msHeaderLocation(active, user?.companyName);

    final name = user == null
        ? ''
        : '${(user.title ?? '').isNotEmpty ? '${user.title} ' : ''}${user.firstName.isNotEmpty ? user.firstName : user.fullName}';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            // Figma: bell sits 5 px under the 62 px status bar.
            padding: const EdgeInsets.only(top: 5, bottom: 19),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SessionsHeader(
                  greeting: 'Hello, $name',
                  location: location,
                  onBell: () => context.push(Routes.notifications),
                  onAvailability: () => _actions.openAvailability(active),
                ),
                const SizedBox(height: 20),
                SessionsWeekStrip(
                  selected: _selected,
                  today: msDay(now),
                  sessions: active,
                  onSelect: (d) => setState(() => _selected = d),
                  onSwipe: _shiftWeek,
                ),
                const SizedBox(height: 11),
                SessionsTabs(
                  index: _tab,
                  labels: [
                    sessions == null
                        ? 'Upcoming'
                        : 'Upcoming (${upcoming.length})',
                    sessions == null
                        ? 'Completed'
                        : 'Completed (${completed.length})',
                    'Office Hours',
                  ],
                  onChanged: (i) => setState(() => _tab = i),
                ),
                const SizedBox(height: 11),
                AsyncView<List<TrainingSession>>(
                  value: async,
                  compact: true,
                  onRetry: () =>
                      ref.invalidate(mentorSessionsProvider(_window)),
                  data: (_) {
                    final list = switch (_tab) {
                      0 => upcoming,
                      1 => completed,
                      _ => officeHours,
                    };
                    return SessionsDayBody(
                      list: list,
                      placements: placements,
                      now: now,
                      selected: _selected,
                      tab: _tab,
                      onDetails: _actions.openDetails,
                      onAgenda: _actions.openAgenda,
                      onJoin: _actions.joinCall,
                      onAttendance: _actions.takeAttendance,
                      onReschedule: _actions.reschedule,
                      onAddNotes: _actions.addNotes,
                      onAvailability: () => _actions.openAvailability(active),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
