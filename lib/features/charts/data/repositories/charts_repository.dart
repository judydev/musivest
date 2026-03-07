import 'package:musivest/features/charts/data/datasources/lastfm_charts_datasource.dart';
import 'package:musivest/features/charts/domain/entities/chart_entry.dart';
import 'package:musivest/features/charts/domain/repositories/charts_repository_interface.dart';

/// Implementation of [IChartsRepository] using Last.fm API.
class ChartsRepository implements IChartsRepository {
  ChartsRepository({LastFmChartsDatasource? datasource})
      : _datasource = datasource ?? LastFmChartsDatasource();

  final LastFmChartsDatasource _datasource;

  @override
  Future<List<ChartEntry>> getTopTracks({int limit = 50, int page = 1}) async {
    return _datasource.getTopTracks(limit: limit, page: page);
  }
}
