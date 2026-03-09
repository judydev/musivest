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

  /// Inserts a follow relationship. Throws if not authenticated.
  Future<UserFollow> follow(String followingId) async {
    final followerId = _currentUserId;
    if (followerId == null) {
      throw Exception('Must be authenticated to follow');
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
      throw Exception('Must be authenticated to unfollow');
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

  /// Returns mutual connections: users currentUserId follows who also follow currentUserId.
  Future<List<AppUser>> getMutualConnections({int limit = 10, int offset = 0}) async {
    final currentUserId = _currentUserId;
    if (currentUserId == null) return [];

    final response = await _client.rpc(
      'get_mutual_connections',
      params: {
        'p_user_id': currentUserId,
        'p_limit': limit,
        'p_offset': offset,
      },
    );

    return (response as List)
        .map((e) => AppUser.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
