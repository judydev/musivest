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
}
