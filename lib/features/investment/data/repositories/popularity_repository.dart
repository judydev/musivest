import 'package:musivest/features/investment/presentation/line_chart.dart';

import '../cache/user_track_investments_cache.dart';
import '../datasources/supabase_popularity_datasource.dart';

/// Repository for popularity chart data.
class PopularityRepository {
  PopularityRepository({
    SupabasePopularityDatasource? datasource,
    UserTrackInvestmentsCache? userTrackInvestmentsCache,
  })  : _datasource = datasource ?? SupabasePopularityDatasource(),
        _userTrackInvestmentsCache =
            userTrackInvestmentsCache ?? UserTrackInvestmentsCache.instance;

  final SupabasePopularityDatasource _datasource;
  final UserTrackInvestmentsCache _userTrackInvestmentsCache;

  /// Fetches popularity data points for a single track.
  Future<List<ChartPoint>> getTrackPopularityPoints(String trackId) async {
    return _datasource.getPopularityPoints(trackId);
  }

  /// Fetches popularity for tracks the current user has invested in and
  /// returns the weighted average per date. Weights are the user's investment
  /// amount per track so the average reflects their portfolio.
  Future<List<ChartPoint>> getAveragePopularityForCurrentUser() async {
    final trackInvestments =
        await _userTrackInvestmentsCache.getOrFetch();

    final trackIdToInvestmentAmount = <String, double>{};
    for (final t in trackInvestments) {
      final invested = t.trackInvestments.fold<double>(
        0,
        (sum, ti) => sum + ti.investmentAmount,
      );
      if (invested > 0) trackIdToInvestmentAmount[t.track.id] = invested;
    }

    if (trackIdToInvestmentAmount.isEmpty) return [];

    final allPoints = await Future.wait(
      trackIdToInvestmentAmount.keys.map((id) => _datasource.getPopularityPoints(id)),
    );

    // Group by date: for each date, collect (score, weight) pairs
    final byDate = <DateTime, List<({double score, double weight})>>{};
    final trackIds = trackIdToInvestmentAmount.keys.toList();
    for (var i = 0; i < trackIds.length; i++) {
      final trackId = trackIds[i];
      final weight = trackIdToInvestmentAmount[trackId] ?? 0;
      if (weight <= 0) continue;
      final points = allPoints[i];
      for (final p in points) {
        final day = DateTime(p.date.year, p.date.month, p.date.day);
        byDate
            .putIfAbsent(day, () => [])
            .add((score: p.amount, weight: weight));
      }
    }

    return byDate.entries
        .map((e) {
          final pairs = e.value;
          final totalWeight = pairs.fold<double>(0, (s, p) => s + p.weight);
          if (totalWeight <= 0) return ChartPoint(date: e.key, amount: 0);
          final weightedSum =
              pairs.fold<double>(0, (s, p) => s + p.score * p.weight);
          return ChartPoint(
            date: e.key,
            amount: weightedSum / totalWeight,
          );
        })
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }
}
