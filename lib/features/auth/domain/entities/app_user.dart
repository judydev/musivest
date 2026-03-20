/// Domain entity for an authenticated user.
class AppUser {
  const AppUser({
    required this.id,
    this.username,
    this.avatarUrl,
    this.isArtist = false,
    this.favoriteGenres,
  });

  final String id;
  final String? username;
  final String? avatarUrl;
  final bool isArtist;
  final List<String>? favoriteGenres;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final genresRaw = json['favorite_genres'];
    List<String>? genres;
    if (genresRaw is String && genresRaw.isNotEmpty) {
      genres = genresRaw
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return AppUser(
      id: json['id'] as String,
      username: json['username'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      isArtist: json['is_artist'] as bool? ?? false,
      favoriteGenres: genres,
    );
  }
}
