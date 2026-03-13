import '../entities/app_user.dart';

/// Repository contract for auth operations.
abstract interface class IAuthRepository {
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
