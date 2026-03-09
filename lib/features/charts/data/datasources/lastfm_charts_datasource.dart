import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:musivest/core/config/charts_config.dart';
import 'package:musivest/features/charts/domain/entities/chart_entry.dart';

/// Last.fm API datasource: chart.getTopTracks and track.getInfo.
/// Requires LASTFM_API_KEY in .env (free at https://www.last.fm/api/account/create).
class LastFmChartsDatasource {
  static const _baseUrl = 'https://ws.audioscrobbler.com/2.0/';

  /// Returns current playcount for a track, or null if not found / API error.
  Future<int?> getTrackPlayCount(String artist, String track) async {
    final apiKey = lastFmApiKey;
    if (apiKey.isEmpty || artist.isEmpty || track.isEmpty) {
      return null;
    }

    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'method': 'track.getInfo',
        'api_key': apiKey,
        'artist': artist,
        'track': track,
        'format': 'json',
      },
    );

    try {
      final response = await http.get(uri);
      if (response.statusCode != 200) return null;

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final trackData = json['track'] as Map<String, dynamic>?;
      if (trackData == null) return null;

      final playcount = trackData['playcount'];
      if (playcount == null) return null;

      return int.tryParse(playcount.toString());
    } catch (_) {
      return null;
    }
  }

  Future<List<ChartEntry>> getTopTracks({int limit = 50, int page = 1}) async {
    final apiKey = lastFmApiKey;
    if (apiKey.isEmpty) {
      return [];
    }

    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'method': 'chart.gettoptracks',
        'api_key': apiKey,
        'format': 'json',
        'limit': limit.toString(),
        'page': page.toString(),
      },
    );

    final response = await http.get(uri);
    if (response.statusCode != 200) return [];

    return _parseResponse(response.body, page, limit);
  }

  List<ChartEntry> _parseResponse(String body, int page, int limit) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final tracks = json['tracks'] as Map<String, dynamic>?;
      if (tracks == null) return [];

      final trackList = tracks['track'];
      if (trackList == null) return [];

      final list = trackList is List ? trackList : [trackList];
      final startRank = (page - 1) * limit + 1;

      return List.generate(list.length, (i) {
        final t = list[i] as Map<String, dynamic>;
        final artist = t['artist'];
        final artistName = artist is Map
            ? (artist['name'] as String? ?? '')
            : (artist is String ? artist : '');
        final images = t['image'] as List?;
        String artworkUrl = '';
        if (images != null && images.isNotEmpty) {
          for (final img in images) {
            if (img is Map && img['#text'] != null && (img['#text'] as String).isNotEmpty) {
              artworkUrl = img['#text'] as String;
              break;
            }
          }
        }
        return ChartEntry(
          rank: startRank + i,
          trackName: (t['name'] as String?) ?? '',
          artistName: artistName,
          artworkUrl: artworkUrl,
          playCount: int.tryParse(t['playcount']?.toString() ?? '') ?? 0,
          listeners: int.tryParse(t['listeners']?.toString() ?? '') ?? 0,
        );
      });
    } catch (_) {
      return [];
    }
  }
}
