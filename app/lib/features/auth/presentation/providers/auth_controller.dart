import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../di/auth_di.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/login.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthState {
  const AuthState({required this.status, this.user, this.message});

  final AuthStatus status;
  final AppUser? user;

  /// One-shot info shown on the login screen (e.g. "session expired").
  final String? message;

  bool get isStudent => user?.role == UserRole.student;

  bool get isMentor => user?.role == UserRole.mentor;

  static const unknown = AuthState(status: AuthStatus.unknown);
  static const signedOut = AuthState(status: AuthStatus.unauthenticated);
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    ref.read(watchSessionExpiryProvider)(() {
      _clear(message: 'Your session has expired. Please log in again.');
    });
    Future.microtask(_restore);
    return AuthState.unknown;
  }

  Future<void> _restore() async {
    final user = await ref.read(restoreSessionProvider)();
    state = user == null
        ? AuthState.signedOut
        : AuthState(status: AuthStatus.authenticated, user: user);
  }

  /// Throws [AppException] with a user-facing message on failure.
  Future<void> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final AppUser user;
    try {
      user = await ref.read(loginProvider)(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
    } on UnsupportedRoleException {
      state = const AuthState(status: AuthStatus.unauthenticated);
      rethrow;
    }
    state = AuthState(status: AuthStatus.authenticated, user: user);
  }

  Future<void> refreshUser() async {
    try {
      final user = await ref.read(getCurrentUserProvider)();
      state = AuthState(status: AuthStatus.authenticated, user: user);
    } catch (_) {}
  }

  Future<void> logout() async {
    await ref.read(logoutProvider)();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Drops the one-shot [AuthState.message] once the login screen has shown it.
  void consumeMessage() {
    if (state.message == null) return;
    state = AuthState(status: state.status, user: state.user);
  }

  Future<void> _clear({String? message}) async {
    await ref.read(clearSessionProvider)();
    state = AuthState(status: AuthStatus.unauthenticated, message: message);
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// Convenience: the signed-in user (null while unknown/signed out).
final currentUserProvider = Provider<AppUser?>(
  (ref) => ref.watch(authControllerProvider).user,
);
