import 'package:musivest/features/charts/domain/entities/chart_entry.dart';
import 'package:musivest/features/investment/domain/entities/track.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';

/// Converts [ChartEntry] to [TrackInvestments] for use in FeedCard.
TrackInvestments chartEntryToTrackInvestments(ChartEntry entry) {
  return TrackInvestments(
    id: 'chart-${entry.rank}',
    track: Track(
      id: 'chart-${entry.rank}',
      artworkUrl: entry.artworkUrl,
      artistName: entry.artistName,
      trackName: entry.trackName,
      artistImageUrl: '',
    ),
    userId: '',
    trackInvestments: [],
  );
}
