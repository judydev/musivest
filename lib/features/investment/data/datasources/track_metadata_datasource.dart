import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../../domain/entities/track.dart';

/// Loads track metadata from assets (tracks.json + artists.json).
/// Used to enrich user_investments with track names, artist names, artwork, etc.
class TrackMetadataDatasource {
  TrackMetadataDatasource();

  static Future<Map<String, Track>> loadTrackMetadata() async {
    final trackJson = await rootBundle.loadString('assets/fakedata/tracks.json');
    final artistJson = await rootBundle.loadString('assets/fakedata/artists.json');

    final trackList = _toList(jsonDecode(trackJson));
    final artistList = _toList(jsonDecode(artistJson));

    final artistById = <String, Map<String, dynamic>>{};
    for (final a in artistList) {
      if (a is Map<String, dynamic> && a['id'] is String) {
        artistById[a['id'] as String] = a;
      }
    }

    final result = <String, Track>{};
    for (final t in trackList) {
      if (t is! Map<String, dynamic>) continue;
      final trackId = (t['id'] as String?)?.trim();
      if (trackId == null || trackId.isEmpty) continue;

      final artistId = t['artistId'] as String? ?? '';
      final artistMap = artistById[artistId];
      final artworkUrl = (t['artworkUrl'] as String?) ?? '';

      result[trackId] = Track(
        id: trackId,
        artistId: artistId,
        artworkUrl: artworkUrl,
        artistName: (artistMap?['artistName'] as String?) ?? 'Unknown',
        trackName: (t['trackName'] as String?) ?? trackId,
        artistImageUrl: artworkUrl,
        youtubeUrl: (t['youtubeUrl'] as String?) ?? '',
        videoAssetPath: (t['videoAssetPath'] as String?) ?? '',
        autoAssetPath: (t['autoAssetPath'] as String?) ?? '',
        popularity: 50,
      );
    }
    return result;
  }

  static List<dynamic> _toList(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic>) return [decoded];
    return [];
  }
}
