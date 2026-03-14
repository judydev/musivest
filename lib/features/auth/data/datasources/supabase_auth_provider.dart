import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:musivest/features/feed/data/cache/home_page_cache.dart';
import 'package:musivest/features/investment/data/cache/tastemaker_scores_cache.dart';
import 'package:musivest/features/investment/data/cache/track_popularity_cache.dart';
import 'package:musivest/features/investment/data/cache/user_track_investments_cache.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/datasources/auth_provider_interface.dart';
import '../../domain/entities/app_user.dart';

/// Supabase implementation of [IAuthProvider].
/// User profile (username, avatar_url, is_artist) is loaded from the [users] table.
class SupabaseAuthProvider implements IAuthProvider {
  /// Returns true if the current user has an active session.
  /// Use for quick auth checks without an auth repository instance.
  static bool get hasActiveSession =>
      Supabase.instance.client.auth.currentUser != null;

  /// Returns true if the current user is logged in with a non-anonymous account
  /// (has valid email). Use to gate actions that require a permanent account.
  static bool get isNonAnonymousUser {
    final user = Supabase.instance.client.auth.currentUser;
    return user != null && user.isAnonymous != true;
  }

  SupabaseAuthProvider({GoTrueClient? auth})
      : _auth = auth ?? Supabase.instance.client.auth {
    _auth.onAuthStateChange.listen(_onAuthStateChange);
  }

  final GoTrueClient _auth;
  final SupabaseClient _client = Supabase.instance.client;

  AppUser? _cachedAppUser;
  final StreamController<AppUser?> _authStateController =
      StreamController<AppUser?>.broadcast();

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
    await _client.from('users').upsert(
      {
        'id': user.id,
        if (username != null && username.trim().isNotEmpty) 'username': username.trim(),
      },
      onConflict: 'id',
    );
    final appUser = await _fetchAppUser(user);
    _cachedAppUser = appUser;
    _authStateController.add(appUser);
    return appUser;
  }

  @override
  Future<AppUser> signInAnonymously() async {
    final response = await _auth.signInAnonymously();
    final user = response.user;
    if (user == null) {
      throw AuthException('Anonymous sign-in failed: no user returned');
    }
    await _client.from('users').upsert(
      {'id': user.id},
      onConflict: 'id',
    );
    return _fetchAppUser(user);
  }

  @override
  Future<void> signOut() async {
    _cachedAppUser = null;
    await _auth.signOut();
  }

  @override
  AppUser? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    if (_cachedAppUser?.id == user.id) return _cachedAppUser;
    return AppUser(id: user.id, username: null, avatarUrl: null, isArtist: false);
  }

  @override
  Stream<AppUser?> get authStateChanges => _authStateController.stream;

  @override
  bool get isAuthenticated => SupabaseAuthProvider.hasActiveSession;

  Future<void> _onAuthStateChange(AuthState data) async {
    final user = data.session?.user;
    if (user == null) {
      _cachedAppUser = null;
      _authStateController.add(null);
      HomePageCache.instance.invalidate();
      UserTrackInvestmentsCache.instance.invalidate();
      TrackPopularityCache.instance.invalidate();
      TastemakerScoresCache.instance.invalidate();
      return;
    }
    final appUser = await _fetchAppUser(user);
    _cachedAppUser = appUser;
    _authStateController.add(appUser);
  }

  Future<AppUser> _fetchAppUser(User user) async {
    final row = await _client
      .from('users')
      .select('username, avatar_url, is_artist')
      .eq('id', user.id)
      .maybeSingle();
    return AppUser(
      id: user.id,
      username: row?['username'] as String?,
      avatarUrl: row?['avatar_url'] as String?,
      isArtist: row?['is_artist'] as bool? ?? false,
    );
  }
}
