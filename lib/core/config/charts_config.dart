import 'package:flutter_dotenv/flutter_dotenv.dart';

String get lastFmApiKey => dotenv.get('LASTFM_API_KEY', fallback: '').trim();
