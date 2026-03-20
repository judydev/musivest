import 'package:flutter_dotenv/flutter_dotenv.dart';

String get lastFmApiKey => dotenv.get('LASTFM_API_KEY', fallback: '').trim();

String get spotifyClientId => dotenv.get('SPOTIFY_CLIENT_ID', fallback: '').trim();
String get spotifyClientSecret =>
    dotenv.get('SPOTIFY_CLIENT_SECRET', fallback: '').trim();
