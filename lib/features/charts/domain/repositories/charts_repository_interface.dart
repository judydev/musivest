import 'package:musivest/features/charts/domain/entities/chart_entry.dart';

/// Repository for fetching popular/ranked tracks from charts APIs.
abstract class IChartsRepository {
  /// Fetches top tracks by popularity (e.g. Last.fm global chart).
  /// [limit] max results (default 50), [page] for pagination (1-based).
  Future<List<ChartEntry>> getTopTracks({int limit = 50, int page = 1});
}
