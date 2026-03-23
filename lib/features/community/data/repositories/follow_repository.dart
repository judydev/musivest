import 'package:musivest/features/auth/domain/entities/app_user.dart';

import '../../domain/entities/user_follow.dart';
import '../../domain/repositories/follow_repository_interface.dart';
import '../datasources/supabase_follow_datasource.dart';

/// Implementation of [IFollowRepository] using Supabase.
class FollowRepository implements IFollowRepository {
  FollowRepository({SupabaseFollowDatasource? datasource})
      : _datasource = datasource ?? SupabaseFollowDatasource();

  final SupabaseFollowDatasource _datasource;

  @override
  Future<void> follow(String followingId) async {
    await _datasource.follow(followingId);
  }

  @override
  Future<void> unfollow(String followingId) async {
    await _datasource.unfollow(followingId);
  }

  @override
  Future<bool> isFollowing(String userId) async {
    return _datasource.isFollowing(userId);
  }

  @override
  Future<List<UserFollow>> getFollowing(
      {int limit = 50, int offset = 0}) async {
    return _datasource.getFollowing(limit: limit, offset: offset);
  }

  @override
  Future<int> getFollowerCount(String userId) async {
    return _datasource.getFollowerCount(userId);
  }

  @override
  Future<List<UserFollow>> getFollowers(String userId,
      {int limit = 50, int offset = 0}) async {
    return _datasource.getFollowers(userId, limit: limit, offset: offset);
  }

  @override
  Future<List<AppUser>> getMutualConnections(
      {int limit = 10, int offset = 0}) async {
    return _datasource.getMutualConnections(limit: limit, offset: offset);
  }

  @override
  Future<List<AppUser>> getUsers({int limit = 10, int offset = 0}) async {
    return _datasource.getUsers(limit: limit, offset: offset);
  }
}
