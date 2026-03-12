/// Generic cache manager for keyed values with optional TTL and invalidation.
class CacheManager<T> {
  T? _value;
  String? _key;
  DateTime? _expiresAt;

  /// Returns cached value if [key] matches and cache is valid (not expired).
  /// Otherwise fetches via [fetch], stores the result, and returns it.
  /// When [key] is empty, skips cache and always fetches.
  Future<T> getOrFetch(
    String key,
    Future<T> Function() fetch, {
    Duration? ttl,
  }) async {
    if (key.isEmpty) return fetch();

    final now = DateTime.now();
    final isValid = _value != null &&
        _key == key &&
        (_expiresAt == null || now.isBefore(_expiresAt!));

    if (isValid) return _value as T;

    final result = await fetch();
    _value = result;
    _key = key;
    _expiresAt = ttl != null ? now.add(ttl) : null;
    return result;
  }

  /// Clears the cache. Call after mutations that invalidate the data.
  void invalidate() {
    _value = null;
    _key = null;
    _expiresAt = null;
  }
}
