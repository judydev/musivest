import 'package:musivest/features/investment/data/repositories/popularity_repository.dart';
import 'package:musivest/features/investment/presentation/line_chart.dart';

/// Caches popularity data per track. Uses cache first, fetches when expired.
/// LRU eviction keeps memory bounded (max 20 entries).
class TrackPopularityCache {
  TrackPopularityCache._({
    PopularityRepository? popularityRepository,
  }) : _repository = popularityRepository ?? PopularityRepository();

  /// Shared instance for app-wide caching.
  static final TrackPopularityCache instance = TrackPopularityCache._();

  final PopularityRepository _repository;
  static const int _maxSize = 20;
  final _cache = <String, ({List<ChartPoint> value, DateTime expiresAt})>{};
  final _accessOrder = <String>[];

  static const _defaultTtl = Duration(minutes: 5);

  void _evictIfNeeded() {
    while (_cache.length >= _maxSize && _accessOrder.isNotEmpty) {
      final oldest = _accessOrder.removeAt(0);
      _cache.remove(oldest);
    }
  }

  /// Returns cached popularity if valid, otherwise fetches from the repository.
  Future<List<ChartPoint>> getOrFetch(String trackId, {Duration? ttl}) async {
    if (trackId.isEmpty) return [];

    final now = DateTime.now();
    final entry = _cache[trackId];
    if (entry != null && now.isBefore(entry.expiresAt)) {
      _accessOrder.remove(trackId);
      _accessOrder.add(trackId);
      return entry.value;
    }

    final result = await _repository.getTrackPopularityPoints(trackId);
    _cache.remove(trackId);
    _accessOrder.remove(trackId);
    _evictIfNeeded();
    _cache[trackId] = (
      value: result,
      expiresAt: now.add(ttl ?? _defaultTtl),
    );
    _accessOrder.add(trackId);
    return result;
  }

  /// Clears the cache for a track, or all tracks if [trackId] is null.
  void invalidate([String? trackId]) {
    if (trackId == null) {
      _cache.clear();
      _accessOrder.clear();
    } else {
      _cache.remove(trackId);
      _accessOrder.remove(trackId);
    }
  }
}
