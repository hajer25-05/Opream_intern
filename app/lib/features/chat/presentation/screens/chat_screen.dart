import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../di/chat_di.dart';
import '../../domain/entities/chat_message.dart';
import '../providers/chat_providers.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_header.dart';
import '../widgets/message_bubble.dart';
import '../widgets/thread_initials.dart';

// Not in Figma — built in the app's visual language (white page, Inter,
// #1D4DA1 primary, light-blue search-bar fill for incoming bubbles).

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.threadId, this.title});

  final String threadId;
  final String? title;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  static const _pollEvery = Duration(seconds: 10);

  final _input = TextEditingController();
  Timer? _poll;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(_pollEvery, (_) {
      if (mounted) ref.invalidate(threadMessagesProvider(widget.threadId));
    });
    _input.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _poll?.cancel();
    _input.dispose();
    super.dispose();
  }

  String get _title => (widget.title ?? '').trim().isEmpty
      ? 'Conversation'
      : widget.title!.trim();

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      final mentor = ref.read(authControllerProvider).isMentor;
      context.go(mentor ? Routes.mentorHome : Routes.studentHome);
    }
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final ok = await runAction(
      context,
      () => ref.read(sendMessageProvider)(widget.threadId, text),
    );
    if (ok) {
      _input.clear();
      ref.invalidate(threadMessagesProvider(widget.threadId));
      ref.invalidate(threadsProvider);
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);
    final messages = ref.watch(threadMessagesProvider(widget.threadId));
    final initials = initialsOf(_title);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            ChatHeader(title: _title, initials: initials, onBack: _back),
            // Messages
            Expanded(
              child: AsyncView<List<ChatMessage>>(
                value: messages,
                onRetry: () =>
                    ref.invalidate(threadMessagesProvider(widget.threadId)),
                data: (list) {
                  if (list.isEmpty) {
                    return const EmptyState(
                      icon: Icons.chat_bubble_outline_rounded,
                      message:
                          'No messages yet.\nSay hello to start the conversation.',
                    );
                  }
                  final sorted = [...list]
                    ..sort(
                      (a, b) => (a.createdAt ?? DateTime(0)).compareTo(
                        b.createdAt ?? DateTime(0),
                      ),
                    );
                  final items = sorted.reversed
                      .toList(); // newest first for the reversed list
                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final m = items[i];
                      final older = i + 1 < items.length ? items[i + 1] : null;
                      final newDay =
                          older == null ||
                          !_sameDay(older.createdAt, m.createdAt);
                      final mine =
                          me != null && me.id.isNotEmpty && m.senderId == me.id;
                      final showName =
                          !mine &&
                          m.senderName.isNotEmpty &&
                          (older == null ||
                              older.senderId != m.senderId ||
                              newDay);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (newDay && m.createdAt != null)
                            Center(
                              child: ChatDayLabel(Fmt.dayLabel(m.createdAt)),
                            ),
                          ChatBubble(
                            message: m,
                            mine: mine,
                            showName: showName,
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
            ChatComposer(controller: _input, sending: _sending, onSend: _send),
          ],
        ),
      ),
    );
  }

  static bool _sameDay(DateTime? a, DateTime? b) =>
      a != null &&
      b != null &&
      a.year == b.year &&
      a.month == b.month &&
      a.day == b.day;
}
