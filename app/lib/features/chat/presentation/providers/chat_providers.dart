import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di/chat_di.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_thread.dart';

final threadsProvider = FutureProvider.autoDispose<List<ChatThread>>(
  (ref) => ref.watch(getThreadsProvider)(),
);

final threadMessagesProvider = FutureProvider.autoDispose
    .family<List<ChatMessage>, String>(
      (ref, id) => ref.watch(getMessagesProvider)(id),
    );
