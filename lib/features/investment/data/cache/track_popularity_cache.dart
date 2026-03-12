import 'package:musivest/features/investment/data/repositories/popularity_repository.dart';
import 'package:musivest/features/investment/presentation/line_chart.dart';

/// Caches popularity data per track. Uses cache first, fetches when expired.
class TrackPopularityCache {
  TrackPopularityCache._({
    PopularityRepository? popularityRepository,
  }) : _repository = popularityRepository ?? PopularityRepository();

  /// Shared instance for app-wide caching.
  static final TrackPopularityCache instance = TrackPopularityCache._();

  final PopularityRepository _repository;
  final _cache = <String, ({List<ChartPoint> value, DateTime expiresAt})>{};

  static const _defaultTtl = Duration(minutes: 5);

  /// Returns cached popularity if valid, otherwise fetches from the repository.
  Future<List<ChartPoint>> getOrFetch(String trackId, {Duration? ttl}) async {
    if (trackId.isEmpty) return [];

    final now = DateTime.now();
    final entry = _cache[trackId];
    if (entry != null && now.isBefore(entry.expiresAt)) {
      return entry.value;
    }

    final result = await _repository.getPopularityPoints(trackId);
    _cache[trackId] = (
      value: result,
      expiresAt: now.add(ttl ?? _defaultTtl),
    );
    return result;
  }

  /// Clears the cache for a track, or all tracks if [trackId] is null.
  void invalidate([String? trackId]) {
    if (trackId == null) {
      _cache.clear();
    } else {
      _cache.remove(trackId);
    }
  }
}
