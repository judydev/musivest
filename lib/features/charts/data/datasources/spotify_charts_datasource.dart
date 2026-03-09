import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:musivest/core/config/charts_config.dart';

/// Fetches track popularity (0-100) from Spotify Web API.
/// Requires SPOTIFY_CLIENT_ID and SPOTIFY_CLIENT_SECRET in .env.
/// Create an app at https://developer.spotify.com/dashboard to get credentials.
class SpotifyChartsDatasource {
  static const _tokenUrl = 'https://accounts.spotify.com/api/token';
  static const _apiBase = 'https://api.spotify.com/v1';

  String? _accessToken;
  DateTime? _tokenExpiry;

  /// Returns popularity (0-100) and Spotify track ID, or null if not found.
  /// Use for storing history; [getTrackPopularity] for simple lookup.
  Future<({int popularity, String spotifyTrackId})?> getTrackPopularityWithId(
    String artist,
    String track,
  ) async {
    if (artist.isEmpty || track.isEmpty) return null;

    final token = await _getAccessToken();
    if (token == null) return null;

    final query = 'artist:$artist track:$track';
    final uri = Uri.parse('$_apiBase/search').replace(
      queryParameters: {
        'q': query,
        'type': 'track',
        'limit': '1',
      },
    );

    try {
      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode != 200) return null;

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final tracks = json['tracks'] as Map<String, dynamic>?;
      if (tracks == null) return null;

      final items = tracks['items'] as List?;
      if (items == null || items.isEmpty) return null;

      final trackData = items.first as Map<String, dynamic>;
      final popularity = trackData['popularity'];
      final id = trackData['id'] as String?;
      if (popularity == null || id == null || id.isEmpty) return null;

      final score = int.tryParse(popularity.toString());
      if (score == null || score < 0 || score > 100) return null;

      return (popularity: score, spotifyTrackId: id);
    } catch (_) {
      return null;
    }
  }

  /// Returns Spotify popularity score (0-100), or null if not found / API error.
  /// Searches by artist + track name; uses first match.
  Future<int?> getTrackPopularity(String artist, String track) async {
    if (artist.isEmpty || track.isEmpty) return null;

    final token = await _getAccessToken();
    if (token == null) return null;

    final query = 'artist:$artist track:$track';
    final uri = Uri.parse('$_apiBase/search').replace(
      queryParameters: {
        'q': query,
        'type': 'track',
        'limit': '1',
      },
    );

    try {
      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode != 200) return null;

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final tracks = json['tracks'] as Map<String, dynamic>?;
      if (tracks == null) return null;

      final items = tracks['items'] as List?;
      if (items == null || items.isEmpty) return null;

      final trackData = items.first as Map<String, dynamic>;
      final popularity = trackData['popularity'];
      if (popularity == null) return null;

      final score = int.tryParse(popularity.toString());
      return score != null && score >= 0 && score <= 100 ? score : null;
    } catch (_) {
      return null;
    }
  }

  /// Returns popularity (0-100) for a track by Spotify ID.
  Future<int?> getTrackPopularityById(String spotifyTrackId) async {
    if (spotifyTrackId.isEmpty) return null;

    final token = await _getAccessToken();
    if (token == null) return null;

    try {
      final response = await http.get(
        Uri.parse('$_apiBase/tracks/$spotifyTrackId'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode != 200) return null;

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final popularity = json['popularity'];
      if (popularity == null) return null;

      final score = int.tryParse(popularity.toString());
      return score != null && score >= 0 && score <= 100 ? score : null;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _getAccessToken() async {
    final clientId = spotifyClientId;
    final clientSecret = spotifyClientSecret;
    if (clientId.isEmpty || clientSecret.isEmpty) return null;

    if (_accessToken != null &&
        _tokenExpiry != null &&
        DateTime.now().isBefore(_tokenExpiry!)) {
      return _accessToken;
    }

    try {
      final credentials = base64Encode(utf8.encode('$clientId:$clientSecret'));
      final response = await http.post(
        Uri.parse(_tokenUrl),
        headers: {
          'Authorization': 'Basic $credentials',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: 'grant_type=client_credentials',
      );

      if (response.statusCode != 200) return null;

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final token = json['access_token'] as String?;
      final expiresIn = json['expires_in'] as num?;

      if (token == null) return null;

      _accessToken = token;
      _tokenExpiry = DateTime.now()
          .add(Duration(seconds: (expiresIn ?? 3600).toInt() - 60));
      return token;
    } catch (_) {
      return null;
    }
  }
}
