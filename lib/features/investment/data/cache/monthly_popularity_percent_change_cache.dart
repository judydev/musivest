import 'package:musivest/core/cache/cache_manager.dart';
import 'package:musivest/features/investment/data/cache/track_popularity_cache.dart';
import 'package:musivest/features/investment/data/repositories/popularity_repository.dart';
import 'package:musivest/features/investment/domain/services/investment_service.dart';
import 'package:musivest/features/investment/presentation/line_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MonthlyPopularityPercentChangeCache {
  MonthlyPopularityPercentChangeCache._({
    CacheManager<List<ChartPoint>>? cache,
    TrackPopularityCache? trackPopularityCache,
    PopularityRepository? popularityRepository,
  })  : _cache = cache ?? CacheManager<List<ChartPoint>>(maxSize: 50),
        _trackPopularityCache = trackPopularityCache ?? TrackPopularityCache.instance,
        _popularityRepository = popularityRepository ?? PopularityRepository(),
        _investmentService = InvestmentService();

  static final MonthlyPopularityPercentChangeCache instance =
      MonthlyPopularityPercentChangeCache._();

  final CacheManager<List<ChartPoint>> _cache;
  final TrackPopularityCache _trackPopularityCache;
  final PopularityRepository _popularityRepository;
  final InvestmentService _investmentService;

  static const _defaultTtl = Duration(days: 1);
  static const _cacheVersion = 'v1';

  Future<List<ChartPoint>> getTrackOrFetch(
    String trackId, {
    Duration? ttl,
  }) async {
    if (trackId.isEmpty) return [];
    return _cache.getOrFetch(
      'monthly-percent:track:$trackId:$_cacheVersion',
      () async {
        final points = await _trackPopularityCache.getOrFetch(trackId);
        return _investmentService.computeThreeMonthPercentChangePoints(points);
      },
      ttl: ttl ?? _defaultTtl,
    );
  }

  Future<List<ChartPoint>> getAverageForCurrentUserOrFetch({
    Duration? ttl,
  }) async {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    return _cache.getOrFetch(
      'monthly-percent:avg:$userId:$_cacheVersion',
      () async {
        final points =
            await _popularityRepository.getAveragePopularityForCurrentUser();
        return _investmentService.computeThreeMonthPercentChangePoints(points);
      },
      ttl: ttl ?? _defaultTtl,
    );
  }

  void invalidate([String? key]) {
    _cache.invalidate(key);
  }
}
