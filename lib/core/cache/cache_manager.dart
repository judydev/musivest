/// Cache manager with max size and LRU eviction. Evicts least recently used
/// items when full.
class CacheManager<T> {
  CacheManager({this.maxSize = 100}) : assert(maxSize > 0);

  /// Maximum number of entries. Older entries are evicted when full.
  final int maxSize;

  final _entries = <String, _CacheEntry<T>>{};
  final _accessOrder = <String>[];

  /// Returns cached value if [key] exists and is valid (not expired).
  /// Otherwise fetches via [fetch], stores the result, and returns it.
  /// When [key] is empty, skips cache and always fetches.
  /// Evicts least recently used entry when cache is full.
  Future<T> getOrFetch(
    String key,
    Future<T> Function() fetch, {
    Duration? ttl,
  }) async {
    if (key.isEmpty) return fetch();

    final now = DateTime.now();
    final entry = _entries[key];

    if (entry != null) {
      final isValid =
          ttl == null || now.isBefore(entry.storedAt.add(ttl));
      if (isValid) {
        _touch(key);
        return entry.value;
      }
      _remove(key);
    }

    final result = await fetch();
    _evictIfNeeded();
    _entries[key] = _CacheEntry(value: result, storedAt: now);
    _accessOrder.add(key);
    return result;
  }

  void _touch(String key) {
    _accessOrder.remove(key);
    _accessOrder.add(key);
  }

  void _remove(String key) {
    _entries.remove(key);
    _accessOrder.remove(key);
  }

  void _evictIfNeeded() {
    while (_entries.length >= maxSize && _accessOrder.isNotEmpty) {
      final oldest = _accessOrder.removeAt(0);
      _entries.remove(oldest);
    }
  }

  /// Clears a specific key or all entries when [key] is null.
  void invalidate([String? key]) {
    if (key == null) {
      _entries.clear();
      _accessOrder.clear();
    } else {
      _remove(key);
    }
  }
}

class _CacheEntry<T> {
  _CacheEntry({required this.value, required this.storedAt});

  final T value;
  final DateTime storedAt;
}
