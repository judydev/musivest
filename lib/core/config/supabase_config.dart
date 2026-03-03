import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart';

/// Supabase project credentials loaded from .env.dev or .env.prod.
/// Use [loadSupabaseConfig] once at startup (after [dotenv.load]).
String get supabaseUrl => _supabaseUrl;
String get supabaseAnonKey => _supabaseAnonKey;

String _supabaseUrl = '';
String _supabaseAnonKey = '';

/// Call after loading dotenv (e.g. in main). Reads SUPABASE_URL and SUPABASE_ANON_KEY.
Future<void> loadSupabaseConfig() async {
  _supabaseUrl = dotenv.get('SUPABASE_URL', fallback: '').trim();
  _supabaseAnonKey = dotenv.get('SUPABASE_ANON_KEY', fallback: '').trim();
  if (_supabaseUrl.isEmpty || _supabaseAnonKey.isEmpty) {
    throw StateError(
      'Missing SUPABASE_URL or SUPABASE_ANON_KEY in env. '
      'Check your .env file and run with --dart-define=ENV=.env',
    );
  }

  await Supabase.initialize(
    url: _supabaseUrl,
    anonKey: _supabaseAnonKey,
    authOptions: FlutterAuthClientOptions(
      detectSessionInUri: false,
    ),
    httpClient: _SupabaseHttpClient(),
  );
}
class _SupabaseHttpClient implements Client {
  @override
  void close() {}

  @override
  Future<Response> delete(Uri url, {Map<String, String>? headers, Object? body, Encoding? encoding}) async {
    try {
      final request = Request('DELETE', url);
      if (headers != null) {
        request.headers.addAll(headers);
      }
      if (body != null) {
        request.body = body.toString();
      }
      if (encoding != null) {
        request.encoding = encoding;
      }
      final streamedResponse = await send(request);
      return Response.fromStream(streamedResponse);
    } catch (e) {
      rethrow;      
    }
  }

  @override
  Future<Response> get(Uri url, {Map<String, String>? headers}) async {
    try {
      final request = Request('GET', url);
      if (headers != null) {
        request.headers.addAll(headers);
      }
      final streamedResponse = await send(request);
      return Response.fromStream(streamedResponse);
    } catch (e) {
      rethrow;      
    }
  }

  @override
  Future<Response> head(Uri url, {Map<String, String>? headers}) async {
    try {
      final request = Request('HEAD', url);
      if (headers != null) {
        request.headers.addAll(headers);
      }
      final streamedResponse = await send(request);
      return Response.fromStream(streamedResponse);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Response> patch(Uri url, {Map<String, String>? headers, Object? body, Encoding? encoding}) async {
    try {
      final request = Request('PATCH', url);
      if (headers != null) {
        request.headers.addAll(headers);
      }
      if (body != null) {
        request.body = body.toString();
      }
      if (encoding != null) {
        request.encoding = encoding;
      }
      final streamedResponse = await send(request);
      return Response.fromStream(streamedResponse);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Response> post(Uri url, {Map<String, String>? headers, Object? body, Encoding? encoding}) async {
    try {
      final request = Request('POST', url);
      if (headers != null) {
        request.headers.addAll(headers);
      }
      if (body != null) {
        request.body = body.toString();
      }
      if (encoding != null) {
        request.encoding = encoding;
      }
      final streamedResponse = await send(request);
      return Response.fromStream(streamedResponse);
    } on SocketException catch (e) {
      throw Exception('Network connection failed: ${e.message}');
    } on AuthRetryableFetchException catch (e) {
      throw Exception('Supabase client AuthRetryableFetchException: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Response> put(Uri url, {Map<String, String>? headers, Object? body, Encoding? encoding}) async {
    try {
      final request = Request('PUT', url);
      if (headers != null) {
        request.headers.addAll(headers);
      }
      if (body != null) {
        request.body = body.toString();
      }
      if (encoding != null) {
        request.encoding = encoding;
      }
      final streamedResponse = await send(request);
      return Response.fromStream(streamedResponse);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<String> read(Uri url, {Map<String, String>? headers}) async {
    try {
      final request = Request('GET', url);
      if (headers != null) {
        request.headers.addAll(headers);
      }
      final streamedResponse = await send(request);
      final response = await Response.fromStream(streamedResponse);
      return response.body;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Uint8List> readBytes(Uri url, {Map<String, String>? headers}) async {
    try {
      final request = Request('GET', url);
      if (headers != null) {
        request.headers.addAll(headers);
      }
      final streamedResponse = await send(request);
      if (streamedResponse.statusCode < 200 || streamedResponse.statusCode >= 300) {
        final bodyBytes = await streamedResponse.stream.toBytes();
        final bodyString = utf8.decode(bodyBytes, allowMalformed: true);
        throw Exception('HTTP Error ${streamedResponse.statusCode}: ${streamedResponse.reasonPhrase ?? 'Unknown error'}. Body: $bodyString');
      }
      return await streamedResponse.stream.toBytes();
    } on SocketException catch (e) {
      throw Exception('Network connection failed: ${e.message}');
    } on AuthRetryableFetchException catch (e) {
      throw Exception('Supabase client AuthRetryableFetchException: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<StreamedResponse> send(BaseRequest request) async {
    try {
      return await request.send();
    } on SocketException catch (e) {
      throw Exception('Network connection failed: ${e.message}');
    } on AuthRetryableFetchException catch (e) {
      throw Exception('Supabase client AuthRetryableFetchException: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }
}
