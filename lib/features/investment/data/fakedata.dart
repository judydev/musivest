import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:musivest/features/investment/presentation/line_chart.dart';
import 'package:musivest/features/investment/domain/entities/track.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';

/// Bundle of all fake data loaded from artists.json and tracks.json.
class FakeDataBundle {
  FakeDataBundle({
    required this.fakeUsers,
    required this.fakeArtists,
    required this.fakeWorks,
    required this.trackInvestmentsList,
  });

  /// Users (tastemakers) derived from artists: name, avatarUrl, percentChange, score.
  final List<Map<String, String>> fakeUsers;

  /// Artists for Community Artists tab: artistName, percentChange.
  final List<Map<String, String>> fakeArtists;

  /// Works (tracks) for Community Works tab: artworkUrl, trackName, artistName, percentChange.
  final List<Map<String, String>> fakeWorks;

  /// Track investments for feed, account, investment views.
  final List<TrackInvestments> trackInvestmentsList;

  /// Items with non-empty investments for the account page.
  List<TrackInvestments> get myTrackInvestments =>
      trackInvestmentsList
          .where((ti) => ti.trackInvestments.isNotEmpty)
          .take(5)
          .toList();
}

Future<FakeDataBundle>? _bundleFuture;

/// Loads all fake data from artists.json and tracks.json.
/// Result is cached; subsequent calls return the same future.
Future<FakeDataBundle> loadFakeDataBundle() async {
  _bundleFuture ??= _loadFakeDataBundleImpl();
  return _bundleFuture!;
}

Future<FakeDataBundle> _loadFakeDataBundleImpl() async {
  final artistJson = await rootBundle.loadString('assets/fakedata/artists.json');
  final trackJson = await rootBundle.loadString('assets/fakedata/tracks.json');
  final artistList = _toArtistList(jsonDecode(artistJson));
  final trackList = _toTrackList(jsonDecode(trackJson));

  if (artistList.isEmpty || trackList.isEmpty) {
    throw FormatException('artists.json or tracks.json must be a non-empty array.');
  }

  final artistById = <String, Map<String, dynamic>>{};
  for (final a in artistList) {
    if (a is Map<String, dynamic> && a['id'] is String) {
      artistById[a['id'] as String] = a;
    }
  }

  final uniqueProfileUrls = artistById.values
      .map((a) => (a['profileUrl'] as String?) ?? '')
      .where((u) => u.isNotEmpty)
      .toSet()
      .toList();
  final imageFutures = uniqueProfileUrls.map(_spotifyOEmbedThumbnailUrl);
  final images = await Future.wait(imageFutures);
  final profileUrlToImage = {
    for (var i = 0; i < uniqueProfileUrls.length; i++)
      uniqueProfileUrls[i]: images[i],
  };

  // fakeUsers: first 10 artists as tastemakers
  final fakeUsers = <Map<String, String>>[];
  for (var i = 0; i < artistList.length && i < 10; i++) {
    final a = artistList[i] as Map<String, dynamic>;
    final name = (a['artistName'] as String?) ?? 'Artist $i';
    final profileUrl = (a['profileUrl'] as String?) ?? '';
    final avatarUrl = profileUrlToImage[profileUrl] ?? 'https://i.pravatar.cc/150?img=${i + 10}';
    fakeUsers.add({
      'name': name,
      'avatarUrl': avatarUrl,
      'percentChange': '${i.isEven ? '+' : '-'}${(5 + i * 2).toStringAsFixed(2)}%',
      'score': (2.5 + 0.1 * i).toStringAsFixed(1),
    });
  }

  // fakeArtists: all artists with percentChange
  final fakeArtists = <Map<String, String>>[];
  for (var i = 0; i < artistList.length; i++) {
    final a = artistList[i] as Map<String, dynamic>;
    fakeArtists.add({
      'artistName': (a['artistName'] as String?) ?? 'Artist $i',
      'percentChange': '${i.isEven ? '+' : '-'}${(3 + i * 1.5).toStringAsFixed(2)}%',
    });
  }

  // fakeWorks: tracks with artist lookup
  final fakeWorks = <Map<String, String>>[];
  for (var i = 0; i < trackList.length; i++) {
    final t = trackList[i] as Map<String, dynamic>;
    final artistId = t['artistId'] as String? ?? '';
    final artistMap = artistById[artistId];
    final artistName = (artistMap?['artistName'] as String?) ?? 'Unknown';
    final artworkUrl = (t['artworkUrl'] as String?)?.trim() ?? '';
    fakeWorks.add({
      'artworkUrl': artworkUrl.isEmpty ? 'https://via.placeholder.com/96x96.png?text=${i + 1}' : artworkUrl,
      'trackName': (t['trackName'] as String?) ?? 'Track $i',
      'artistName': artistName,
      'percentChange': '${i.isEven ? '+' : '-'}${(3 + i * 1.5).toStringAsFixed(2)}%',
    });
  }

  // trackInvestmentsList: full TrackInvestments from tracks + artists
  final trackInvestmentsList = <TrackInvestments>[];
  for (var i = 0; i < trackList.length; i++) {
    final trackMap = trackList[i] as Map<String, dynamic>;
    final artistId = trackMap['artistId'] as String? ?? '';
    final artistMap = artistById[artistId];
    final artistProfileUrl = (artistMap?['profileUrl'] as String?) ?? '';
    final artistImageUrl = profileUrlToImage[artistProfileUrl] ?? '';

    final track = Track(
      id: (trackMap['id'] as String?)?.trim().isNotEmpty == true
          ? trackMap['id'] as String
          : 'track-$i',
      artistId: artistId,
      artworkUrl: (trackMap['artworkUrl'] as String?) ?? '',
      artistName: (artistMap?['artistName'] as String?) ?? '',
      trackName: (trackMap['trackName'] as String?) ?? '',
      artistImageUrl: artistImageUrl,
      youtubeUrl: (trackMap['youtubeUrl'] as String?) ?? '',
      videoAssetPath: (trackMap['videoAssetPath'] as String?) ?? '',
      popularity: 40 + (i % 30), // base for % growth vs Spotify current (0-100)
    );

    final hasInvestments = i % 3 != 2; // skip every 3rd for variety
    trackInvestmentsList.add(TrackInvestments(
      id: 'trackinv-${track.id}',
      track: track,
      userId: i % 2 == 0 ? 'user-1' : 'user-2',
      trackInvestments: hasInvestments
          ? [
              TrackInvestment(
                id: 'trackinv-${track.id}-1',
                investmentAmount: 100.0 + i * 10,
                investmentDate: DateTime.now().subtract(Duration(days: i % 7)),
              ),
            ]
          : [],
    ));
  }

  return FakeDataBundle(
    fakeUsers: fakeUsers,
    fakeArtists: fakeArtists,
    fakeWorks: fakeWorks,
    trackInvestmentsList: trackInvestmentsList,
  );
}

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

/// Loads all tracks from artists.json and tracks.json.
/// Uses [loadFakeDataBundle] under the hood.
Future<List<TrackInvestments>> loadAllTrackInvestments() async {
  final bundle = await loadFakeDataBundle();
  return bundle.trackInvestmentsList;
}

/// Loads the featured track from artists.json and tracks.json.
/// Supports both single-object and array formats.
/// Throws on asset/parse errors.
Future<TrackInvestments> loadTrackInvestments() async {
  try {
    final artistJson = await rootBundle.loadString(
      'assets/fakedata/artists.json',
    );
    final trackJson = await rootBundle.loadString(
      'assets/fakedata/tracks.json',
    );

    final artistDecoded = jsonDecode(artistJson);
    final trackDecoded = jsonDecode(trackJson);

    final artistMap = _toArtistMap(artistDecoded, preferredTrackArtistId: 'tame-impala');
    final trackMap = _toTrackMap(trackDecoded, preferredId: 'dracula');

    if (artistMap == null || trackMap == null) {
      throw FormatException(
        'artists.json or tracks.json has invalid format. '
        'Expected object or non-empty array with id, artistName/profileUrl (artists) '
        'and id, trackName, artistId (tracks).',
      );
    }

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
      popularity: 45,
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
  } on FormatException catch (e) {
    throw FormatException('Invalid fakedata JSON: ${e.message}');
  } catch (e) {
    throw StateError('loadTrackInvestments failed: $e');
  }
}

/// Normalizes artist JSON to a List of Maps.
List<dynamic> _toArtistList(dynamic decoded) {
  if (decoded is List) return decoded;
  if (decoded is Map<String, dynamic>) return [decoded];
  return [];
}

/// Normalizes track JSON to a List of Maps.
List<dynamic> _toTrackList(dynamic decoded) {
  if (decoded is List) return decoded;
  if (decoded is Map<String, dynamic>) return [decoded];
  return [];
}

/// Normalizes artist JSON to a single Map. Handles object or array.
Map<String, dynamic>? _toArtistMap(dynamic decoded, {String? preferredTrackArtistId}) {
  if (decoded is Map<String, dynamic>) {
    return decoded;
  }
  if (decoded is List && decoded.isNotEmpty) {
    final list = decoded;
    if (preferredTrackArtistId != null) {
      for (final item in list) {
        if (item is Map<String, dynamic> && item['id'] == preferredTrackArtistId) {
          return item;
        }
      }
    }
    final first = list.first;
    return first is Map<String, dynamic> ? first : null;
  }
  return null;
}

/// Normalizes track JSON to a single Map. Handles object or array.
Map<String, dynamic>? _toTrackMap(dynamic decoded, {String? preferredId}) {
  if (decoded is Map<String, dynamic>) {
    return decoded;
  }
  if (decoded is List && decoded.isNotEmpty) {
    final list = decoded;
    if (preferredId != null) {
      for (final item in list) {
        if (item is Map<String, dynamic> && item['id'] == preferredId) {
          return item;
        }
      }
    }
    final first = list.first;
    return first is Map<String, dynamic> ? first : null;
  }
  return null;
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
