import 'package:musivest/features/investment/presentation/line_chart.dart';
import 'package:musivest/features/investment/domain/entities/track.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';

List<ChartPoint> generatePoints() {
  return [
    ChartPoint(date: DateTime.now(), amount: 100),
    ChartPoint(date: DateTime.now().add(const Duration(days: 1)), amount: 400),
    ChartPoint(date: DateTime.now().add(const Duration(days: 2)), amount: 200),
    ChartPoint(date: DateTime.now().add(const Duration(days: 3)), amount: 400),
    ChartPoint(date: DateTime.now().add(const Duration(days: 4)), amount: 500),
    ChartPoint(date: DateTime.now().add(const Duration(days: 5)), amount: 100),
  ];
}

final List<TrackInvestments> fakeTrackInvestmentsList = [
  TrackInvestments(
    id: 'trackinv-1',
    track: Track(
      id: 'track-1',
      artworkUrl: 'https://via.placeholder.com/150x150.png?text=Track+1',
      artistName: 'Artist One',
      name: 'First Hit Song',
    ),
    userId: 'user-1',
    trackInvestments: [
      TrackInvestment(
        id: 'trackinv1-1',
        investmentAmount: 100.0,
        investmentDate: DateTime.now().subtract(const Duration(days: 10)),
      ),
      TrackInvestment(
        id: 'trackinv1-2',
        investmentAmount: 250.0,
        investmentDate: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ],
  ),
  TrackInvestments(
    id: 'trackinv-2',
    track: Track(
      id: 'track-2',
      artworkUrl: 'https://via.placeholder.com/150x150.png?text=Track+2',
      artistName: 'Artist Two',
      name: 'Second Summer Jam',
    ),
    userId: 'user-1',
    trackInvestments: [
      TrackInvestment(
        id: 'trackinv2-1',
        investmentAmount: 50.0,
        investmentDate: DateTime.now().subtract(const Duration(days: 7)),
      ),
      TrackInvestment(
        id: 'trackinv2-2',
        investmentAmount: 120.0,
        investmentDate: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ],
  ),
  TrackInvestments(
    id: 'trackinv-3',
    track: Track(
      id: 'track-3',
      artworkUrl: 'https://via.placeholder.com/150x150.png?text=Track+3',
      artistName: 'Artist Three',
      name: 'The Acoustic Ballad',
    ),
    userId: 'user-2',
    trackInvestments: [
      TrackInvestment(
        id: 'trackinv3-1',
        investmentAmount: 300.0,
        investmentDate: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ],
  ),
  TrackInvestments(
    id: 'trackinv-4',
    track: Track(
      id: 'track-4',
      artworkUrl: 'https://via.placeholder.com/150x150.png?text=Track+4',
      artistName: 'Artist Four',
      name: 'The Dance Party',
    ),
    userId: 'user-2',
    trackInvestments: [],
  ),
  TrackInvestments(
    id: 'trackinv-5',
    track: Track(
      id: 'track-5',
      artworkUrl: 'https://via.placeholder.com/150x150.png?text=Track+5',
      artistName: 'Artist Five',
      name: 'The Hip Hop Hit',
    ),
    userId: 'user-2',
    trackInvestments: [],
  ),
];