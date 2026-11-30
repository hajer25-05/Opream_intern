import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../chat/di/chat_di.dart';
import '../../../chat/domain/entities/chat_thread.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../sessions/di/sessions_di.dart';
import '../../../sessions/domain/entities/session_geofence.dart';
import '../../../sessions/domain/entities/training_session.dart';
import '../../../sessions/presentation/providers/sessions_providers.dart';
import '../../di/placements_di.dart';
import '../../domain/entities/placement.dart';
import '../providers/placements_providers.dart';
import 'students_tokens.dart';

enum _BtnKind { secondary, primary, danger }

class _Btn extends StatelessWidget {
  const _Btn({
    required this.label,
    required this.icon,
    required this.iconW,
    required this.iconH,
    required this.onTap,
    this.kind = _BtnKind.secondary,
    this.hPad = 12,
  });

  final String label;
  final String icon;
  final double iconW;
  final double iconH;
  final VoidCallback onTap;
  final _BtnKind kind;
  final double hPad;

  @override
  Widget build(BuildContext context) {
    final bg = switch (kind) {
      _BtnKind.secondary => msSurfaceHigh,
      _BtnKind.primary => msPrimary,
      _BtnKind.danger => msError,
    };
    final fg = kind == _BtnKind.secondary ? msOnSurface : Colors.white;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 28,
          padding: EdgeInsets.symmetric(horizontal: hPad),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            boxShadow: kind == _BtnKind.secondary ? null : msShadow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FigmaIcon(icon, width: iconW, height: iconH),
              const SizedBox(width: 6),
              Text(label, style: msText(12, FontWeight.w600, fg, lh: 16)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The per-health action buttons and their API calls.
class StudentCardActions extends ConsumerWidget {
  const StudentCardActions({super.key, required this.placement});

  final Placement placement;

  String get _name => placement.student.name;

  String? get _branchId => placement.branchId;

  List<String> get _leadIds {
    final id = placement.supervisorUserId;
    return id == null ? const [] : [id];
  }

  Future<void> _message(BuildContext context, WidgetRef ref) async {
    final userId = placement.student.userId;
    if (userId == null || userId.isEmpty) {
      showMessage(context, '$_name has no app account yet.', error: true);
      return;
    }
    final getThreads = ref.read(getThreadsProvider);
    final createThread = ref.read(createThreadProvider);
    try {
      ChatThread? thread;
      try {
        final threads = await getThreads();
        for (final t in threads) {
          if (t.subject == _name || t.participants.contains(_name)) {
            thread = t;
            break;
          }
        }
      } catch (_) {}
      thread ??= await createThread(participantIds: [userId], subject: _name);
      if (thread.id.isEmpty)
        throw Exception('Could not open the conversation.');
      if (context.mounted)
        await context.push(Routes.chat(thread.id, title: _name));
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  Future<void> _schedule(BuildContext context, WidgetRef ref) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
      helpText: '1:1 with $_name',
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(hours: 1))),
    );
    if (time == null || !context.mounted) return;
    final start = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    final end = start.add(const Duration(minutes: 30));
    final branchId = _branchId;
    final ok = await runAction(
      context,
      () => ref.read(createSessionProvider)(
        placementId: placement.id,
        title: '1:1 with $_name',
        start: start,
        end: end,
        geofence: SessionGeofence(branchId: branchId),
      ),
      success: '1:1 with $_name scheduled',
    );
    if (ok) {
      ref.invalidate(mentorSessionsProvider);
      ref.invalidate(placementSessionsProvider(placement.id));
    }
  }

  Future<void> _contactLead(BuildContext context, WidgetRef ref) async {
    final text = await promptText(
      context,
      title: 'Contact program lead',
      hint: 'Describe the concern about $_name…',
      confirm: 'Send',
    );
    if (text == null || !context.mounted) return;
    final createThread = ref.read(createThreadProvider);
    final sendMessage = ref.read(sendMessageProvider);
    try {
      final thread = await createThread(
        participantIds: _leadIds,
        subject: 'Escalation: $_name',
      );
      if (thread.id.isEmpty)
        throw Exception('Could not open the conversation.');
      await sendMessage(thread.id, text);
      ref.invalidate(threadsProvider);
      if (context.mounted)
        await context.push(Routes.chat(thread.id, title: 'Escalation: $_name'));
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  Future<void> _intervene(BuildContext context, WidgetRef ref) async {
    final text = await promptText(
      context,
      title: 'Intervene: $_name',
      hint: 'What happened and what action is needed?',
      confirm: 'Report',
    );
    if (text == null || !context.mounted) return;
    final ok = await runAction(
      context,
      () => ref.read(reportViolationProvider)(
        placement.id,
        severity: 'Medium',
        description: text,
      ),
      success: 'Intervention reported',
    );
    if (ok) ref.invalidate(mentorPlacementsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void detail() => context.push(Routes.mentorStudent(placement.id));
    final message = _Btn(
      label: 'Message',
      icon: '$msAssets/message.svg',
      iconW: 13.333,
      iconH: 13.333,
      onTap: () => _message(context, ref),
    );
    final buttons = switch (placement.health) {
      PlacementHealth.onTrack => [
        message,
        _Btn(
          label: 'Evaluate',
          icon: '$msAssets/evaluate.svg',
          iconW: 13.333,
          iconH: 13.333,
          kind: _BtnKind.primary,
          hPad: 14,
          onTap: detail,
        ),
      ],
      PlacementHealth.needsAttention => [
        _Btn(
          label: 'Schedule 1:1',
          icon: '$msAssets/calendar_add.svg',
          iconW: 12.667,
          iconH: 13.333,
          hPad: 14,
          onTap: () => _schedule(context, ref),
        ),
      ],
      PlacementHealth.atRisk => [
        _Btn(
          label: 'Contact Lead',
          icon: '$msAssets/contact_card.svg',
          iconW: 16,
          iconH: 12,
          onTap: () => _contactLead(context, ref),
        ),
        _Btn(
          label: 'Intervene',
          icon: '$msAssets/exclamation.svg',
          iconW: 2.667,
          iconH: 12,
          kind: _BtnKind.danger,
          hPad: 14,
          onTap: () => _intervene(context, ref),
        ),
      ],
      PlacementHealth.exemplary => [
        message,
        _Btn(
          label: 'Review Portfolio',
          icon: '$msAssets/eye.svg',
          iconW: 14.667,
          iconH: 10,
          kind: _BtnKind.primary,
          hPad: 14,
          onTap: detail,
        ),
      ],
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          buttons[i],
        ],
      ],
    );
  }
}
