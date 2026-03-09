/// Domain entity for an authenticated user.
class AppUser {
  const AppUser({
    required this.id,
    this.username,
    this.avatarUrl,
    this.isArtist = false,
  });

  final String id;
  final String? username;
  final String? avatarUrl;
  final bool isArtist;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      username: json['username'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      isArtist: json['is_artist'] as bool? ?? false,
    );
  }
}
