import 'package:musivest/features/auth/domain/entities/app_user.dart';

import '../entities/user_follow.dart';

/// Repository for follow/unfollow operations.
abstract interface class IFollowRepository {
  /// Follows the user with [followingId]. Current user is the follower.
  Future<void> follow(String followingId);

  /// Unfollows the user with [followingId].
  Future<void> unfollow(String followingId);

  /// Returns true if the current user follows [userId].
  Future<bool> isFollowing(String userId);

  /// Returns follow relationships where current user is the follower.
  Future<List<UserFollow>> getFollowing({int limit = 10, int offset = 0});

  /// Returns the number of followers for [userId].
  Future<int> getFollowerCount(String userId);

  /// Returns follow relationships where [userId] is being followed.
  Future<List<UserFollow>> getFollowers(String userId, {int limit = 10, int offset = 0});

  /// Returns a list of mutual connections of the current user
  Future<List<AppUser>> getMutualConnections({int limit = 10, int offset = 0});

  /// Returns all users, paginated.
  Future<List<AppUser>> getUsers({int limit = 10, int offset = 0});
}
