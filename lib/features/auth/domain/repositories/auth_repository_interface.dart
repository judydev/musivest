import '../entities/app_user.dart';

/// Repository contract for auth operations.
abstract interface class IAuthRepository {
  Future<void> sendOtp({required String email});

  Future<AppUser> verifyOtp({
    required String email,
    required String token,
  });

  Future<AppUser> signInAnonymously();

  Future<void> signOut();

  AppUser? get currentUser;

  Stream<AppUser?> get authStateChanges;
}
