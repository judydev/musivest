import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:musivest/features/investment/presentation/line_chart.dart';
import 'package:musivest/features/investment/domain/entities/track.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';

final fakeUsers = List.generate(10, (index) {
  // fake data
  return {
    'name': 'User ${index + 1}',
    'avatarUrl': 'https://i.pravatar.cc/150?img=${index + 10}',
    'percentChange': '${index.isEven ? '+' : '-'}${(5 + index * 2).toStringAsFixed(2)}%',
    'score': (2.5 + 0.1 * index).toStringAsFixed(1),
  };
});

/// Fake artists for Community Artists tab: artistName, percentChange.
final fakeArtists = [
  {'artistName': 'The Roots', 'percentChange': '+12.45%'},
  {'artistName': 'Dua Lipa', 'percentChange': '-3.20%'},
  {'artistName': 'Tame Impala', 'percentChange': '+8.90%'},
  {'artistName': 'Billie Eilish', 'percentChange': '+15.33%'},
  {'artistName': 'Kendrick Lamar', 'percentChange': '-1.55%'},
  {'artistName': 'Phoebe Bridgers', 'percentChange': '+22.10%'},
  {'artistName': 'BTS', 'percentChange': '+5.67%'},
  {'artistName': 'Taylor Swift', 'percentChange': '+18.02%'},
  {'artistName': 'Arctic Monkeys', 'percentChange': '-2.88%'},
  {'artistName': 'SZA', 'percentChange': '+9.41%'},
  {'artistName': 'Olivia Rodrigo', 'percentChange': '+11.20%'},
  {'artistName': 'The Weeknd', 'percentChange': '-4.15%'},
  {'artistName': 'Lana Del Rey', 'percentChange': '+6.78%'},
  {'artistName': 'Drake', 'percentChange': '+14.90%'},
  {'artistName': 'Florence + The Machine', 'percentChange': '-0.92%'},
];

/// Fake works (tracks) for Community Works tab: artworkUrl, trackName, artistName, percentChange.
final fakeWorks = List.generate(12, (index) {
  final names = [
    'First Light', 'Summer Jam', 'Midnight Drive', 'Ocean View',
    'City Lights', 'Desert Wind', 'Rainy Day', 'Starlight',
    'Horizon', 'Echoes', 'Silent Storm', 'Golden Hour',
  ];
  final artists = [
    'Artist One', 'Artist Two', 'Artist Three', 'Artist Four',
    'Artist Five', 'Artist Six', 'Artist Seven', 'Artist Eight',
    'Artist Nine', 'Artist Ten', 'Artist Eleven', 'Artist Twelve',
  ];
  return {
    'artworkUrl': 'https://via.placeholder.com/96x96.png?text=${index + 1}',
    'trackName': names[index % names.length],
    'artistName': artists[index % artists.length],
    'percentChange': '${index.isEven ? '+' : '-'}${(3 + index * 1.5).toStringAsFixed(2)}%',
  };
});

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
      trackName: 'First Hit Song',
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
      trackName: 'Second Summer Jam',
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
      trackName: 'The Acoustic Ballad',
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
      trackName: 'The Dance Party',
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
      trackName: 'The Hip Hop Hit',
    ),
    userId: 'user-2',
    trackInvestments: [],
  ),
];

/// Fake "my" track investments for the account page.
/// Returns items with non-empty investments for demo.
List<TrackInvestments> get myTrackInvestments =>
    fakeTrackInvestmentsList
        .where((ti) => ti.trackInvestments.isNotEmpty)
        .take(5)
        .toList();

Future<TrackInvestments> loadDraculaTrackInvestments() async {
  final artistJson = await rootBundle.loadString(
    'assets/fakedata/artists.json',
  );
  final trackJson = await rootBundle.loadString(
    'assets/fakedata/tracks.json',
  );

  final artistMap = jsonDecode(artistJson) as Map<String, dynamic>;
  final trackMap = jsonDecode(trackJson) as Map<String, dynamic>;

  final artistProfileUrl = (artistMap['profileUrl'] as String?) ?? '';
  final artistImageUrl =
      artistProfileUrl.isNotEmpty ? await _spotifyOEmbedThumbnailUrl(artistProfileUrl) : '';

  final track = Track(
    id: (trackMap['id'] as String?)?.trim().isNotEmpty == true
        ? trackMap['id'] as String
        : 'dracula',
    artistId: (trackMap['artistId'] as String?) ?? (artistMap['id'] as String?) ?? '',
    artworkUrl: (trackMap['artworkUrl'] as String?) ?? '',
    artistName: (artistMap['artistName'] as String?) ?? '',
    trackName: (trackMap['trackName'] as String?) ?? '',
    artistImageUrl: artistImageUrl,
    youtubeUrl: (trackMap['youtubeUrl'] as String?) ?? '',
    videoAssetPath: (trackMap['videoAssetPath'] as String?) ?? '',
  );

  return TrackInvestments(
    id: 'trackinv-dracula',
    track: track,
    userId: 'user-1',
    trackInvestments: [
      TrackInvestment(
        id: 'trackinv-dracula-1',
        investmentAmount: 175.0,
        investmentDate: DateTime.now().subtract(const Duration(days: 8)),
      ),
      TrackInvestment(
        id: 'trackinv-dracula-2',
        investmentAmount: 60.0,
        investmentDate: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ],
  );
}

Future<String> _spotifyOEmbedThumbnailUrl(String spotifyUrl) async {
  try {
    final uri = Uri.https('open.spotify.com', '/oembed', {'url': spotifyUrl});
    final response = await http.get(uri);
    if (response.statusCode != 200) return '';
    final map = jsonDecode(response.body);
    final thumbnailUrl = (map is Map<String, dynamic>) ? map['thumbnail_url'] : null;
    return thumbnailUrl is String ? thumbnailUrl : '';
  } catch (_) {
    return '';
  }
}
