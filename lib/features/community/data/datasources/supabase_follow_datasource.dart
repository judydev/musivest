import 'package:musivest/features/auth/domain/entities/app_user.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/user_follow.dart';

/// Supabase implementation for follow data operations.
class SupabaseFollowDatasource {
  SupabaseFollowDatasource({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const _table = 'user_follows';

  String? get _currentUserId => _client.auth.currentUser?.id;

  /// Waits for auth session to restore (e.g. on app startup). Returns user id or null after timeout.
  Future<String?> _waitForSession() async {
    try {
      await _client.auth.onAuthStateChange
          .where((s) => s.session != null)
          .first
          .timeout(const Duration(seconds: 3));
      return _client.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  /// Inserts a follow relationship. Throws if not authenticated.
  Future<UserFollow> follow(String followingId) async {
    final followerId = _currentUserId;
    if (followerId == null) {
      throw Exception('Please log in first');
    }
    if (followerId == followingId) {
      throw Exception('Cannot follow yourself');
    }

    final response = await _client.from(_table).insert({
      'follower_id': followerId,
      'following_id': followingId,
    }).select().single();

    return UserFollow.fromJson(Map<String, dynamic>.from(response));
  }

  /// Deletes the follow relationship. Throws if not authenticated.
  Future<void> unfollow(String followingId) async {
    final followerId = _currentUserId;
    if (followerId == null) {
      throw Exception('Please log in first');
    }

    await _client.from(_table).delete().match({
      'follower_id': followerId,
      'following_id': followingId,
    });
  }

  /// Returns true if current user follows [userId].
  Future<bool> isFollowing(String userId) async {
    final followerId = _currentUserId;
    if (followerId == null) return false;

    final response = await _client
        .from(_table)
        .select('follower_id')
        .eq('follower_id', followerId)
        .eq('following_id', userId)
        .maybeSingle();

    return response != null;
  }

  /// Returns follow rows where current user is the follower.
  Future<List<UserFollow>> getFollowing({int limit = 50, int offset = 0}) async {
    final followerId = _currentUserId;
    if (followerId == null) return [];

    final response = await _client
        .from(_table)
        .select()
        .eq('follower_id', followerId)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    return (response as List)
        .map((e) => UserFollow.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Returns the number of followers for [userId].
  Future<int> getFollowerCount(String userId) async {
    return _client.from(_table).count().eq('following_id', userId);
  }

  /// Returns follow rows where [userId] is being followed.
  Future<List<UserFollow>> getFollowers(String userId,
      {int limit = 50, int offset = 0}) async {
    final response = await _client
        .from(_table)
        .select()
        .eq('following_id', userId)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    return (response as List)
        .map((e) => UserFollow.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Returns all users from the users table, paginated.
  Future<List<AppUser>> getUsers({int limit = 10, int offset = 0}) async {
    try {
      final response = await _client
          .from('users')
          .select('id, username, avatar_url, is_artist')
          .order('id')
          .range(offset, offset + limit - 1);

      final list = response as List?;
      if (list == null) return [];
      return list
          .map((e) => AppUser.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to load users: $e');
    }
  }

  /// Returns mutual connections: users currentUserId follows who also follow currentUserId.
  /// Waits briefly for auth session restore on first load (Supabase restores session asynchronously).
  Future<List<AppUser>> getMutualConnections({int limit = 10, int offset = 0}) async {
    var currentUserId = _currentUserId;
    if (currentUserId == null) {
      currentUserId = await _waitForSession();
      if (currentUserId == null) return [];
    }

    try {
      final response = await _client.rpc(
        'get_mutual_connections',
        params: {
          'p_user_id': currentUserId,
          'p_limit': limit,
          'p_offset': offset,
        },
      );

      final list = response as List?;
      if (list == null) return [];
      return list
          .map((e) => AppUser.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to load mutual connections: $e');
    }
  }
}
