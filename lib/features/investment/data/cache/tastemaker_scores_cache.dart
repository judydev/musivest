import 'package:musivest/core/cache/cache_manager.dart';
import 'package:musivest/core/constants.dart';
import 'package:musivest/features/investment/data/cache/user_track_investments_cache.dart';
import 'package:musivest/features/investment/data/repositories/popularity_repository.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';
import 'package:musivest/features/investment/domain/services/investment_service.dart';
import 'package:musivest/features/investment/presentation/line_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Earliest date the user first put money into this track (first buy). If there
/// are no positive lots, falls back to the earliest transaction date.
DateTime? _earliestFirstInvestmentDate(TrackInvestments ti) {
  final txs = ti.trackInvestments;
  if (txs.isEmpty) return null;
  final buys = txs.where((t) => t.investmentAmount > 0).toList();
  final pool = buys.isNotEmpty ? buys : txs;
  return pool
      .map((t) => t.investmentDate)
      .reduce((a, b) => a.isBefore(b) ? a : b);
}

DateTime _monthStart(DateTime d) => DateTime(d.year, d.month);

/// Popularity score at the user's initial investment month.
/// If that month is missing from [points], uses the latest available month
/// before it. If none exists, falls back to the earliest point.
double? _popularityAtInitialInvestmentMonth(
  List<ChartPoint> points,
  DateTime firstInvestmentDate,
) {
  if (points.isEmpty) return null;
  final targetMonth = _monthStart(firstInvestmentDate);

  // Prefer the exact investment month.
  for (final p in points) {
    if (_monthStart(p.date) == targetMonth) {
      return p.amount;
    }
  }

  // Otherwise, use the latest month before the target month.
  ChartPoint? best;
  for (final p in points) {
    final month = _monthStart(p.date);
    if (!month.isAfter(targetMonth)) {
      if (best == null || month.isAfter(_monthStart(best.date))) {
        best = p;
      }
    }
  }
  if (best != null) return best.amount;
  return points.first.amount;
}

/// Cached result: track investments with their tastemaker scores and percent changes.
typedef TastemakerScoresResult = ({
  List<TrackInvestments> trackInvestmentsList,
  List<int> scores,
  List<double> percentChanges,
});

/// Computes tastemaker scores and popularity % changes for each track in [list].
/// Used by [TastemakerScoresCache] and community/leaderboard views for any user.
Future<TastemakerScoresResult> computeTastemakerScoresForTracks(
  List<TrackInvestments> list,
  PopularityRepository popularityRepository,
) async {
  if (list.isEmpty) {
    return (
      trackInvestmentsList: <TrackInvestments>[],
      scores: <int>[],
      percentChanges: <double>[],
    );
  }

  final service = InvestmentService();
  final allPoints = await Future.wait(
    list.map((t) => popularityRepository.getTrackPopularityPoints(t.track.id)),
  );

  final scores = <int>[];
  final percentChanges = <double>[];

  for (var i = 0; i < list.length; i++) {
    final ti = list[i];
    final points = [...allPoints[i]]..sort((a, b) => a.date.compareTo(b.date));
    if (points.length < 2) {
      scores.add(defaultTastemakerScore);
      percentChanges.add(defaultPercentChange);
      continue;
    }

    final entryDate = _earliestFirstInvestmentDate(ti);
    if (entryDate == null) {
      scores.add(defaultTastemakerScore);
      percentChanges.add(defaultPercentChange);
      continue;
    }

    final entryPopularity = _popularityAtInitialInvestmentMonth(points, entryDate);
    final last = points.last.amount;
    if (entryPopularity == null || entryPopularity == 0) {
      scores.add(defaultTastemakerScore);
      percentChanges.add(defaultPercentChange);
    } else {
      final yieldPercentage =
          service.calculateTrackPopularityChangePercentage(
        currentPopularity: last,
        entryPopularity: entryPopularity,
      );
      scores.add(
        service.calculateTrackTastemakerScore(yieldPercentage: yieldPercentage),
      );
      percentChanges.add(yieldPercentage);
    }
  }

  return (
    trackInvestmentsList: list,
    scores: scores.isEmpty ? [defaultTastemakerScore] : scores,
    percentChanges:
        percentChanges.isEmpty ? [defaultPercentChange] : percentChanges,
  );
}

/// Average tastemaker score and formatted avg % change for display (e.g. [Account], community).
({int avgScore, String percentLabel}) aggregateTastemakerDisplayStats(
  TastemakerScoresResult result,
) {
  if (result.scores.isEmpty) {
    return (avgScore: defaultTastemakerScore, percentLabel: '—');
  }
  final avgScore =
      (result.scores.reduce((a, b) => a + b) / result.scores.length).round();
  final avgPct = result.percentChanges.isEmpty
      ? defaultPercentChange
      : (result.percentChanges.reduce((a, b) => a + b) /
          result.percentChanges.length);
  final sign = avgPct >= 0 ? '+' : '';
  final percentLabel = '$sign${avgPct.toStringAsFixed(2)}%';
  return (avgScore: avgScore, percentLabel: percentLabel);
}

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
  static const _cacheVersion = 'v2';

  /// Returns cached track investments with scores and percent changes.
  Future<TastemakerScoresResult> getOrFetch({Duration? ttl}) async {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    return _cache.getOrFetch(
      'tastemaker:$userId:$_cacheVersion',
      () => _computeScores(),
      ttl: ttl ?? _defaultTtl,
    );
  }

  Future<TastemakerScoresResult> _computeScores() async {
    final list = await _userTrackInvestmentsCache.getOrFetch();
    return computeTastemakerScoresForTracks(list, _popularityRepository);
  }

  void invalidate() {
    _cache.invalidate();
  }
}
