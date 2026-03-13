import '../entities/app_user.dart';

/// Port for the auth backend (e.g. Supabase).
/// Supports email OTP and anonymous sign-in.
abstract interface class IAuthProvider {
  /// Returns true if the email is already registered.
  Future<bool> emailExists(String email);

  Future<void> sendOtp({required String email});

  Future<AppUser> verifyOtp({
    required String email,
    required String token,
    String? username,
  });

  Future<AppUser> signInAnonymously();

  Future<void> signOut();

  AppUser? get currentUser;

  Stream<AppUser?> get authStateChanges;

  /// Returns true if the current user has an active session.
  bool get isAuthenticated;
}
