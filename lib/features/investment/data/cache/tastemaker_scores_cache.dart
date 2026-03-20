import 'package:musivest/core/cache/cache_manager.dart';
import 'package:musivest/core/theme.dart';
import 'package:musivest/features/investment/data/cache/user_track_investments_cache.dart';
import 'package:musivest/features/investment/data/repositories/popularity_repository.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';
import 'package:musivest/features/investment/domain/services/investment_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Cached result: track investments with their tastemaker scores and percent changes.
typedef TastemakerScoresResult = ({
  List<TrackInvestments> trackInvestmentsList,
  List<int> scores,
  List<double> percentChanges,
});

/// Caches tastemaker scores and percent changes for the current user's tracks.
/// Uses [UserTrackInvestmentsCache] as data source. Invalidate on logout.
class TastemakerScoresCache {
  TastemakerScoresCache._({
    CacheManager<TastemakerScoresResult>? cache,
    UserTrackInvestmentsCache? userTrackInvestmentsCache,
    PopularityRepository? popularityRepository,
  })  : _cache = cache ?? CacheManager<TastemakerScoresResult>(maxSize: 5),
        _userTrackInvestmentsCache =
            userTrackInvestmentsCache ?? UserTrackInvestmentsCache.instance,
        _popularityRepository = popularityRepository ?? PopularityRepository();

  static final TastemakerScoresCache instance = TastemakerScoresCache._();

  final CacheManager<TastemakerScoresResult> _cache;
  final UserTrackInvestmentsCache _userTrackInvestmentsCache;
  final PopularityRepository _popularityRepository;

  static const _defaultTtl = Duration(minutes: 5);

  /// Returns cached track investments with scores and percent changes.
  Future<TastemakerScoresResult> getOrFetch({Duration? ttl}) async {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    return _cache.getOrFetch(
      'tastemaker:$userId',
      () => _computeScores(),
      ttl: ttl ?? _defaultTtl,
    );
  }

  Future<TastemakerScoresResult> _computeScores() async {
    final list = await _userTrackInvestmentsCache.getOrFetch();
    if (list.isEmpty) {
      return (
        trackInvestmentsList: <TrackInvestments>[],
        scores: <int>[],
        percentChanges: <double>[],
      );
    }

    final service = InvestmentService();
    final allPoints = await Future.wait(
      list.map((t) => _popularityRepository.getTrackPopularityPoints(t.track.id)),
    );

    final scores = <int>[];
    final percentChanges = <double>[];

    for (final points in allPoints) {
      if (points.length >= 2) {
        final first = points.first.amount;
        final last = points.last.amount;
        if (first != 0) {
          final yieldPercentage =
              service.calculateTrackPopularityChangePercentage(
            currentPopularity: last,
            entryPopularity: first,
          );
          scores.add(
            service.calculateTrackTastemakerScore(yieldPercentage: yieldPercentage),
          );
          percentChanges.add(yieldPercentage);
        } else {
          scores.add(defaultTastemakerScore);
          percentChanges.add(defaultPercentChange);
        }
      } else {
        scores.add(defaultTastemakerScore);
        percentChanges.add(defaultPercentChange);
      }
    }

    return (
      trackInvestmentsList: list,
      scores: scores.isEmpty ? [defaultTastemakerScore] : scores,
      percentChanges:
          percentChanges.isEmpty ? [defaultPercentChange] : percentChanges,
    );
  }

  void invalidate() {
    _cache.invalidate();
  }
}
