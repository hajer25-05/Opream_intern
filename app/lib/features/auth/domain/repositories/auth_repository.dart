import '../entities/app_user.dart';

/// Authentication and session contract. Implementations own token storage.
abstract interface class AuthRepository {
  /// Loads stored tokens; true when an access token is available.
  Future<bool> hasSession();

  /// Signs in and stores the tokens (persisted only when [rememberMe]).
  /// Returns the user embedded in the login response, if any.
  Future<AppUser?> signIn({
    required String account,
    required String password,
    required bool rememberMe,
  });

  /// The signed-in user's profile (`GET /api/auth/me`).
  Future<AppUser> currentUser();

  /// Revokes the refresh token server-side (best effort, never throws).
  Future<void> logout();

  /// Drops the tokens and every locally cached response.
  Future<void> clearSession();

  /// Remembers role + name so the app can start offline.
  Future<void> rememberUser(AppUser user);

  /// The user remembered by [rememberUser] (role + name only), or null.
  AppUser? lastKnownUser();

  /// [handler] runs when the refresh token is rejected mid-session.
  void onSessionExpired(void Function() handler);

  Future<void> forgotPassword(String email);

  Future<void> resetPassword({required String token, required String password});

  Future<void> activate({required String token, required String password});
}
