import 'package:musivest/features/charts/data/datasources/spotify_charts_datasource.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';
import 'package:musivest/features/investment/domain/services/investment_service.dart';

/// Fetches track popularity from Spotify and computes % growth vs track.popularity.
class ChartService {
  ChartService({
    SpotifyChartsDatasource? trackDatasource,
    InvestmentService? investmentService,
  })  : _trackDatasource = trackDatasource ?? SpotifyChartsDatasource(),
        _investmentService = investmentService ?? InvestmentService();

  final SpotifyChartsDatasource _trackDatasource;
  final InvestmentService _investmentService;

  /// Returns formatted percent change (e.g. "+12.5%", "-3.2%", "—") for display.
  /// Uses current popularity from Spotify API vs track.popularity as base.
  Future<String> getPercentChange(TrackInvestments trackInvestments) async {
    final track = trackInvestments.track;

    final currentPopularity =
        await _trackDatasource.getTrackPopularity(track.artistName, track.trackName);
    if (currentPopularity == null) return '—';

    final basePopularity = track.popularity;
    if (basePopularity == null || basePopularity <= 0) return '—';

    final growth =
        _investmentService.calculatePercentageGrowth(basePopularity, currentPopularity);
    final sign = growth >= 0 ? '+' : '';
    return '$sign${growth.toStringAsFixed(2)}%';
  }
}
