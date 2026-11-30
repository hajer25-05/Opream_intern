// Mentor: take attendance for one session (SRS M13).
//
// Two tabs:
//  * QR Code   — shows the session's signed, short-lived check-in token
//                (`GET /api/sessions/:id/qr`) as a QR code and re-fetches it
//                before it expires (default every 30 s), plus a live
//                "x / n checked in" counter that polls the roster every 10 s.
//  * Checklist — the roster (`GET /api/sessions/:id/attendance`) with locally
//                staged manual marks, saved one by one through
//                `POST /api/attendance/manual` with a mandatory (audited)
//                reason, and Accept / Reject for pending excuses
//                (`POST /api/attendance/:id/excuse/decision`).
//
// QR payload choice: the check-in endpoint needs BOTH `sessionId` and
// `qrToken`, and a student may open the scanner without a session selected,
// so unless the API returns a ready-made payload (`qrPayload` / `payload` /
// `qrData`), the QR encodes `{"sessionId": "<id>", "token": "<qrToken>"}`.
// Scanners should also accept a bare token string.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../sessions/domain/entities/training_session.dart';
import '../../domain/entities/attendance_roster_entry.dart';
import '../../domain/entities/session_qr_code.dart';
import '../providers/take_attendance_checklist_state.dart';
import '../providers/take_attendance_providers.dart';
import '../providers/take_attendance_qr_rotation.dart';
import '../widgets/take_attendance_checked_in_card.dart';
import '../widgets/take_attendance_checklist_header.dart';
import '../widgets/take_attendance_instruction_box.dart';
import '../widgets/take_attendance_qr_panel.dart';
import '../widgets/take_attendance_qr_token.dart';
import '../widgets/take_attendance_save_bar.dart';
import '../widgets/take_attendance_session_card.dart';
import '../widgets/take_attendance_student_row.dart';
import '../widgets/take_attendance_tabs.dart';
import '../widgets/take_attendance_tokens.dart';
import '../widgets/take_attendance_top_bar.dart';

// Screen
// ---------------------------------------------------------------------------

class TakeAttendanceScreen extends ConsumerStatefulWidget {
  const TakeAttendanceScreen({
    super.key,
    required this.sessionId,
    this.initialTab = 0,
  });

  final String sessionId;

  /// 0 = QR Code, 1 = Checklist.
  final int initialTab;

  @override
  ConsumerState<TakeAttendanceScreen> createState() =>
      _TakeAttendanceScreenState();
}

class _TakeAttendanceScreenState extends ConsumerState<TakeAttendanceScreen>
    with
        WidgetsBindingObserver,
        TakeAttendanceQrRotation,
        TakeAttendanceChecklistState {
  late int _tab = widget.initialTab.clamp(0, 1);

  @override
  String get sessionId => widget.sessionId;

  @override
  bool get isQrTabActive => _tab == 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual<AsyncValue<SessionQrCode>>(
      takeAttendanceQrProvider(sessionId),
      onQrState,
    );
    if (_tab == 0) startTimers();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    stopTimers();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_tab == 0) {
        startTimers();
        refreshIfExpired();
        ref.invalidate(takeAttendanceRosterProvider(sessionId));
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      stopTimers();
    }
  }

  void _setTab(int i) {
    if (i == _tab) return;
    setState(() => _tab = i);
    if (i == 0) {
      startTimers();
      refreshIfExpired();
      ref.invalidate(takeAttendanceRosterProvider(sessionId));
    } else {
      stopTimers();
    }
  }

  Future<void> _onRefresh() async {
    ref.invalidate(takeAttendanceRosterProvider(sessionId));
    ref.invalidate(takeAttendanceSessionProvider(sessionId));
    if (_tab == 0) refreshQr();
    try {
      await ref.read(takeAttendanceEntriesProvider(sessionId).future);
      if (mounted && saved.isNotEmpty) setState(saved.clear);
    } catch (_) {}
  }

  void _back() {
    final router = GoRouter.maybeOf(context);
    if (router == null) {
      Navigator.of(context).maybePop();
    } else if (router.canPop()) {
      context.pop();
    } else {
      context.go(Routes.mentorSessions);
    }
  }

  // ---- build ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(takeAttendanceClockProvider)();
    final session = ref.watch(takeAttendanceSessionProvider(sessionId));
    final qr = ref.watch(takeAttendanceQrProvider(sessionId));
    final roster = ref.watch(takeAttendanceEntriesProvider(sessionId));

    final fetched = qr.value;
    if (fetched != null && !identical(fetched, qrCode)) {
      qrCode = fetched;
      token = TakeAttendanceQrToken.parse(fetched, sessionId, now);
    }

    final entries = roster.value ?? const <AttendanceRosterEntry>[];
    final pendingChanges = changes(entries);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            TakeAttendanceTopBar(onBack: _back),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _onRefresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: 4, bottom: 24),
                  children: [
                    TakeAttendanceSessionCard(session: session, now: now),
                    const SizedBox(height: 16),
                    TakeAttendanceTabs(
                      index: _tab,
                      labels: const ['QR Code', 'Checklist'],
                      onChanged: _setTab,
                    ),
                    const SizedBox(height: 16),
                    if (_tab == 0)
                      ..._buildQrTab(qr, roster, now, session.value)
                    else
                      ..._buildChecklist(roster, entries),
                  ],
                ),
              ),
            ),
            if (_tab == 1 && roster.hasValue && entries.isNotEmpty)
              TakeAttendanceSaveBar(
                changes: pendingChanges.length,
                saving: saving,
                done: saveDone,
                total: saveTotal,
                onSave: () => save(entries),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildQrTab(
    AsyncValue<SessionQrCode> qr,
    AsyncValue<List<AttendanceRosterEntry>> roster,
    DateTime now,
    TrainingSession? session,
  ) {
    final online = session != null && isOnlineSession(session);
    final hasError = qr.hasError && !qr.isLoading;
    return [
      TakeAttendanceQrPanel(
        qr: qr,
        token: token,
        now: now,
        clock: clockNow,
        onRefresh: refreshQr,
        scheduledRetryAt: hasError ? qrRetryAt : null,
      ),
      const SizedBox(height: 12),
      TakeAttendanceCheckedInCard(
        roster: roster,
        onRetry: () => ref.invalidate(takeAttendanceRosterProvider(sessionId)),
      ),
      const SizedBox(height: 12),
      TakeAttendanceInstructionBox(online: online),
    ];
  }

  List<Widget> _buildChecklist(
    AsyncValue<List<AttendanceRosterEntry>> roster,
    List<AttendanceRosterEntry> entries,
  ) {
    if (!roster.hasValue) {
      return [
        AsyncView<List<AttendanceRosterEntry>>(
          value: roster,
          compact: true,
          onRetry: () =>
              ref.invalidate(takeAttendanceRosterProvider(sessionId)),
          data: (_) => const SizedBox.shrink(),
        ),
      ];
    }
    if (entries.isEmpty) {
      return const [
        EmptyState(
          message: 'No students are enrolled in this session yet.',
          icon: Icons.groups_outlined,
        ),
      ];
    }
    final presentCount = entries.where((e) => effective(e).attended).length;
    return [
      TakeAttendanceChecklistHeader(
        present: presentCount,
        total: entries.length,
        onMarkAllPresent: saving ? null : () => markAllPresent(entries),
      ),
      const SizedBox(height: 8),
      for (final e in entries)
        TakeAttendanceStudentRow(
          entry: e,
          mark: effective(e),
          edited: staged.containsKey(e.key),
          error: rowErrors[e.key],
          enabled: !saving,
          deciding: e.attendanceId != null && deciding.contains(e.attendanceId),
          onToggle: (v) => toggle(e, v),
          onChip: () => pickStatus(e),
          onAccept: () => decideExcuse(e, true),
          onReject: () => decideExcuse(e, false),
        ),
    ];
  }
}
