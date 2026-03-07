import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/datasources/auth_provider_interface.dart';
import '../../domain/entities/app_user.dart';

/// Supabase implementation of [IAuthProvider].
class SupabaseAuthProvider implements IAuthProvider {
  SupabaseAuthProvider({GoTrueClient? auth})
      : _auth = auth ?? Supabase.instance.client.auth;

  final GoTrueClient _auth;
  final SupabaseClient _client = Supabase.instance.client;

  @override
  Future<bool> emailExists(String email) async {
    final result = await _client.rpc('email_exists', params: {'check_email': email});
    return result as bool? ?? false;
  }

  @override
  Future<void> sendOtp({required String email}) async {
    await _auth.signInWithOtp(
      email: email,
      emailRedirectTo: kIsWeb ? null : 'io.supabase.musivest://login-callback/',
    );
  }

  @override
  Future<AppUser> verifyOtp({
    required String email,
    required String token,
    String? username,
  }) async {
    final response = await _auth.verifyOTP(
      type: OtpType.email,
      token: token,
      email: email,
    );
    final user = response.user;
    if (user == null) {
      throw AuthException('Verification failed: no user returned');
    }
    if (username != null && username.trim().isNotEmpty) {
      await _client.from('users').upsert(
        {
          'id': user.id,
          'email': email,
          'username': username.trim(),
        },
        onConflict: 'id',
      );
    }
    return _toAppUser(user);
  }

  @override
  Future<AppUser> signInAnonymously() async {
    final response = await _auth.signInAnonymously();
    final user = response.user;
    if (user == null) {
      throw AuthException('Anonymous sign-in failed: no user returned');
    }
    return _toAppUser(user);
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  AppUser? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : _toAppUser(user);
  }

  @override
  Stream<AppUser?> get authStateChanges =>
      _auth.onAuthStateChange.map((data) {
        final user = data.session?.user;
        return user == null ? null : _toAppUser(user);
      });

  static AppUser _toAppUser(User user) => AppUser(
        id: user.id,
        email: user.email ?? '',
      );
}
