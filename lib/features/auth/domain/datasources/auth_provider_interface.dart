import 'dart:typed_data';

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

  Future<void> signOutAnonymously();

  AppUser? get currentUser;

  Stream<AppUser?> get authStateChanges;

  /// Returns true if the current user has an active session.
  bool get isAuthenticated;

  /// Updates the current user's profile. Pass only fields to update.
  Future<AppUser> updateProfile({
    String? username,
    String? avatarUrl,
    List<String>? favoriteGenres,
  });

  /// Uploads avatar image bytes to storage and returns the public URL.
  Future<String> uploadAvatar(Uint8List imageBytes);

  /// Removes the user's avatar (deletes from storage and clears avatar_url).
  Future<AppUser> removeAvatar();
}
