import 'dart:typed_data';

import '../../domain/datasources/auth_provider_interface.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository_interface.dart';

/// Auth repository that delegates to [IAuthProvider].
class AuthRepository implements IAuthRepository {
  AuthRepository({required IAuthProvider authProvider})
      : _authProvider = authProvider;

  final IAuthProvider _authProvider;

  @override
  Future<bool> emailExists(String email) => _authProvider.emailExists(email);

  @override
  Future<void> sendOtp({required String email}) =>
      _authProvider.sendOtp(email: email);

  @override
  Future<AppUser> verifyOtp({
    required String email,
    required String token,
    String? username,
  }) =>
      _authProvider.verifyOtp(email: email, token: token, username: username);

  @override
  Future<AppUser> signInAnonymously() => _authProvider.signInAnonymously();

  @override
  Future<void> signOut() => _authProvider.signOut();

  @override
  Future<void> signOutAnonymously() => _authProvider.signOutAnonymously();

  @override
  AppUser? get currentUser => _authProvider.currentUser;

  @override
  Stream<AppUser?> get authStateChanges => _authProvider.authStateChanges;

  @override
  bool get isAuthenticated => _authProvider.isAuthenticated;

  @override
  Future<AppUser> updateProfile({
    String? username,
    String? avatarUrl,
    List<String>? favoriteGenres,
  }) =>
      _authProvider.updateProfile(
        username: username,
        avatarUrl: avatarUrl,
        favoriteGenres: favoriteGenres,
      );

  @override
  Future<String> uploadAvatar(Uint8List imageBytes) =>
      _authProvider.uploadAvatar(imageBytes);

  @override
  Future<AppUser> removeAvatar() => _authProvider.removeAvatar();
}
