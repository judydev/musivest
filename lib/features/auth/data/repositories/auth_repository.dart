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
  AppUser? get currentUser => _authProvider.currentUser;

  @override
  Stream<AppUser?> get authStateChanges => _authProvider.authStateChanges;

  @override
  bool get isAuthenticated => _authProvider.isAuthenticated;
}
