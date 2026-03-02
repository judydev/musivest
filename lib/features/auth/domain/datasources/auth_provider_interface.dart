import '../entities/app_user.dart';

/// Port for the auth backend (e.g. Supabase).
/// Supports email OTP and anonymous sign-in.
abstract interface class IAuthProvider {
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
