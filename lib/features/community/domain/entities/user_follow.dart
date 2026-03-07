/// Represents a follow relationship: follower follows following.
class UserFollow {
  const UserFollow({
    required this.followerId,
    required this.followingId,
    this.createdAt,
  });

  final String followerId;
  final String followingId;
  final DateTime? createdAt;

  /// Creates a [UserFollow] from a Supabase row map.
  factory UserFollow.fromJson(Map<String, dynamic> json) {
    return UserFollow(
      followerId: json['follower_id'] as String,
      followingId: json['following_id'] as String,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'follower_id': followerId,
        'following_id': followingId,
        'created_at': createdAt?.toIso8601String(),
      };
}
