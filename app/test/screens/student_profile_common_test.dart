import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opream/core/router/routes.dart';
import 'package:opream/features/applications/domain/entities/offer.dart';
import 'package:opream/core/theme/app_theme.dart';
import 'package:opream/features/chat/domain/entities/chat_message.dart';
import 'package:opream/features/chat/domain/entities/chat_thread.dart';
import 'package:opream/features/chat/presentation/screens/chat_screen.dart';
import 'package:opream/features/notifications/domain/entities/app_notification.dart';
import 'package:opream/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:opream/features/chat/presentation/providers/chat_providers.dart';
import 'package:opream/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:opream/features/profile/presentation/screens/profile_screen.dart';
import 'package:opream/features/applications/presentation/providers/applications_providers.dart';
import 'package:opream/shared/widgets/app_shell.dart';

import '../helpers/render.dart';

List<AppNotification> _notifications() {
  final now = DateTime.now();
  return [
    AppNotification(
      id: 'n1',
      title: 'Interview scheduled',
      body: 'Your interview for Frontend Development Intern at Tech Solutions is on Apr 20 at 11:00 AM.',
      createdAt: now.subtract(const Duration(hours: 2)),
      type: 'interview',
    ),
    AppNotification(
      id: 'n2',
      title: 'New offer received',
      body: 'Tech Solutions sent you an offer. Respond before Apr 30, 2026.',
      createdAt: now.subtract(const Duration(hours: 5)),
      type: 'offer',
    ),
    AppNotification(
      id: 'n3',
      title: 'Application update',
      body: 'Your application for Data Analysis Intern at Global Tech is now Pending review.',
      createdAt: now.subtract(const Duration(days: 1, hours: 1)),
      read: true,
      type: 'application',
    ),
    AppNotification(
      id: 'n4',
      title: 'Exam available',
      body: 'The technical assessment for Software Development Intern is now open.',
      createdAt: now.subtract(const Duration(days: 3)),
      read: true,
      type: 'exam',
    ),
  ];
}

List<ChatThread> _threads() {
  final now = DateTime.now();
  return [
    ChatThread(
      id: 't1',
      subject: 'Ahmed Hassan',
      lastMessage: 'Great work on the dashboard task!',
      updatedAt: now.subtract(const Duration(minutes: 12)),
      unread: 2,
    ),
    ChatThread(
      id: 't2',
      subject: 'Tech Solutions HR',
      lastMessage: 'Please bring your national ID on day one.',
      updatedAt: now.subtract(const Duration(days: 1)),
    ),
  ];
}

// Fixed future deadline so the pending offer stays answerable (and the golden
// stable); past deadlines render as "Expired".
final _deadline = DateTime(2030, 4, 30);

List<Offer> _pendingOffer() => [
  Offer(
    id: 'o1',
    status: 'Pending',
    title: 'Frontend Development Intern',
    companyName: 'Tech Solutions',
    expiresAt: _deadline,
  ),
];

/// Edge cases: every status family, an unknown snake_case status, a lapsed
/// pending offer, plus a live-API-shaped thread (no preview, tagged subject).
List<Offer> _edgeOffers() => [
  ..._pendingOffer(),
  Offer(
    id: 'o2',
    status: 'accepted',
    title: 'Data Analysis Intern',
    companyName: 'Global Tech',
    expiresAt: DateTime(2026, 4, 30),
  ),
  Offer(id: 'o3', status: 'declined', title: 'UI/UX Design Intern', companyName: 'Creative Studio'),
  Offer(
    id: 'o4',
    status: 'under_negotiation_review',
    title: 'Software Development Intern with a very long position title',
    companyName: 'Innovation Hub International Holdings',
    expiresAt: _deadline,
  ),
  Offer(
    id: 'o5',
    status: 'pending',
    title: 'Backend Intern',
    companyName: 'Tech Solutions',
    expiresAt: DateTime(2026, 4, 30),
  ),
];

List<ChatThread> _liveShapedThreads() => [
  ChatThread(
    id: '6b0c82b10ebdf217311cf7f5',
    subject: '[APP-TEST] Mentor to college check-in',
    updatedAt: DateTime.now().subtract(const Duration(minutes: 40)),
  ),
  ChatThread(id: 't9', subject: '#123 — ???'),
];

List<Override> _profileOverrides({
  required List<Offer> offers,
  required List<ChatThread> threads,
  int? unreadTotal,
}) => [
  myOffersProvider.overrideWith((ref) async => offers),
  threadsProvider.overrideWith((ref) async => threads),
  notificationsProvider.overrideWith((ref) async => _notifications()),
  notificationsUnreadTotalProvider.overrideWith((ref) async => unreadTotal),
];

void main() {
  testWidgets('student profile matches design language', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(
      tester,
      const ProfileScreen(),
      name: 'student_profile',
      height: 844,
      navTabs: studentTabs,
      navIndex: 4,
      overrides: [
        ...overrides,
        ..._profileOverrides(offers: _pendingOffer(), threads: _threads(), unreadTotal: 2),
      ],
    );
  });

  testWidgets('student profile full length (incl. Log out)', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(
      tester,
      const ProfileScreen(),
      name: 'student_profile_full',
      height: 1060,
      navTabs: studentTabs,
      navIndex: 4,
      overrides: [
        ...overrides,
        ..._profileOverrides(offers: _pendingOffer(), threads: _threads(), unreadTotal: 2),
      ],
    );
    expect(find.text('Log out'), findsOneWidget);
    expect(find.text('Attendance'), findsOneWidget);
  });

  testWidgets('student profile Attendance row opens the attendance screen', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await loadAppFonts();
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const ProfileScreen()),
        GoRoute(
          path: Routes.studentAttendance,
          builder: (_, _) => const Scaffold(body: Text('ATTENDANCE_SCREEN')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          ...overrides,
          // No offers/threads: the row is visible regardless of placement state.
          ..._profileOverrides(offers: const [], threads: const []),
        ],
        child: MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.tap(find.text('Attendance'));
    await tester.pumpAndSettle();
    expect(find.text('ATTENDANCE_SCREEN'), findsOneWidget);
  });

  testWidgets('student profile offer/thread edge cases', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(
      tester,
      const ProfileScreen(),
      name: 'student_profile_edge',
      height: 1500,
      navTabs: studentTabs,
      navIndex: 4,
      overrides: [
        ...overrides,
        ..._profileOverrides(offers: _edgeOffers(), threads: _liveShapedThreads(), unreadTotal: 37),
      ],
    );
    expect(find.text('Under negotiation review'), findsOneWidget);
    expect(find.textContaining('under_negotiation'), findsNothing);
    expect(find.text('Expired Apr 30,2026'), findsOneWidget); // lapsed pending only
    expect(find.text('Accept'), findsNWidgets(1)); // only the answerable pending offer
    expect(find.text('Tap to open conversation'), findsOneWidget);
    expect(find.text('No messages yet'), findsOneWidget);
    expect(find.text('MT'), findsOneWidget); // '[APP-TEST] Mentor to …'
    expect(find.text('1'), findsOneWidget); // '#123 — ???'
    expect(find.text('37'), findsOneWidget);
  });

  testWidgets('student profile edge cases do not overflow at 320 px', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await loadAppFonts();
    tester.view.physicalSize = const Size(320, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          ...overrides,
          ..._profileOverrides(offers: _edgeOffers(), threads: _liveShapedThreads()),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(size: Size(320, 1600), textScaler: TextScaler.linear(1.2)),
            child: const ProfileScreen(),
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);
    expect(find.text('Respond by Apr 30,2030'), findsOneWidget);
  });

  testWidgets('student profile empty state', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(
      tester,
      const ProfileScreen(),
      name: 'student_profile_empty',
      height: 844,
      navTabs: studentTabs,
      navIndex: 4,
      overrides: [
        ...overrides,
        myOffersProvider.overrideWith((ref) async => <Offer>[]),
        threadsProvider.overrideWith((ref) async => <ChatThread>[]),
        notificationsProvider.overrideWith((ref) async => <AppNotification>[]),
        notificationsUnreadTotalProvider.overrideWith((ref) async => null),
      ],
    );
  });

  testWidgets('notifications list', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(
      tester,
      const NotificationsScreen(),
      name: 'notifications',
      height: 844,
      overrides: [...overrides, notificationsProvider.overrideWith((ref) async => _notifications())],
    );
  });

  testWidgets('notifications empty', (tester) async {
    final overrides = await baseOverrides(user: fakeMentor());
    await renderScreen(
      tester,
      const NotificationsScreen(),
      name: 'notifications_empty',
      height: 844,
      overrides: [...overrides, notificationsProvider.overrideWith((ref) async => <AppNotification>[])],
    );
  });

  testWidgets('chat thread', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    final day = DateTime(2026, 4, 15);
    await renderScreen(
      tester,
      const ChatScreen(threadId: 't1', title: 'Ahmed Hassan'),
      name: 'chat',
      height: 844,
      overrides: [
        ...overrides,
        threadMessagesProvider.overrideWith(
          (ref, id) async => [
            ChatMessage(
              id: 'm1',
              body: 'Hi Sama, welcome to the team! I will be your mentor during the internship.',
              senderId: 'u2',
              senderName: 'Ahmed Hassan',
              createdAt: day.add(const Duration(hours: 9, minutes: 30)),
            ),
            ChatMessage(
              id: 'm2',
              body: 'Thank you, Dr. Ahmed! Happy to be here.',
              senderId: 'u1',
              createdAt: day.add(const Duration(hours: 9, minutes: 34)),
            ),
            ChatMessage(
              id: 'm3',
              body: 'Your first task is on the board. Let me know if anything is unclear.',
              senderId: 'u2',
              senderName: 'Ahmed Hassan',
              createdAt: day.add(const Duration(hours: 9, minutes: 40)),
            ),
            ChatMessage(
              id: 'm4',
              body: 'I pushed the dashboard layout. Could you review it?',
              senderId: 'u1',
              createdAt: day.add(const Duration(days: 1, hours: 14, minutes: 5)),
            ),
            ChatMessage(
              id: 'm5',
              body: 'Great work on the dashboard task!',
              senderId: 'u2',
              senderName: 'Ahmed Hassan',
              createdAt: day.add(const Duration(days: 1, hours: 15, minutes: 12)),
            ),
          ],
        ),
      ],
    );
  });
}
