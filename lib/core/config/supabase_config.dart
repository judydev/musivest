import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Supabase project credentials loaded from .env.dev or .env.prod.
/// Use [loadSupabaseConfig] once at startup (after [dotenv.load]).
String get supabaseUrl => _supabaseUrl;
String get supabaseAnonKey => _supabaseAnonKey;

String _supabaseUrl = '';
String _supabaseAnonKey = '';

/// Call after loading dotenv (e.g. in main). Reads SUPABASE_URL and SUPABASE_ANON_KEY.
void loadSupabaseConfig() {
  _supabaseUrl = dotenv.get('SUPABASE_URL', fallback: '').trim();
  _supabaseAnonKey = dotenv.get('SUPABASE_ANON_KEY', fallback: '').trim();
  if (_supabaseUrl.isEmpty || _supabaseAnonKey.isEmpty) {
    throw StateError(
      'Missing SUPABASE_URL or SUPABASE_ANON_KEY in env. '
      'Check your .env file and run with --dart-define=ENV=.env',
    );
  }
}
