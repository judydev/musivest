/// Domain entity for an authenticated user.
class AppUser {
  const AppUser({
    required this.id,
    this.email,
    this.name,
    this.avatarUrl,
  });

  final String id;
  final String? email;
  final String? name;
  final String? avatarUrl;
}
