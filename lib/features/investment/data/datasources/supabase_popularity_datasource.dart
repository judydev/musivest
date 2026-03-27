import 'package:musivest/features/investment/presentation/line_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase datasource for temp_popularity table (chart data).
class SupabasePopularityDatasource {
  SupabasePopularityDatasource({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const _table = 'temp_popularity';

  DateTime? _parseMonthValue(dynamic raw) {
    if (raw == null) return null;
    final text = raw.toString().trim();
    if (text.isEmpty) return null;
    final parsed = DateTime.tryParse(text);
    if (parsed != null) return DateTime(parsed.year, parsed.month);
    final match = RegExp(r'^(\d{4})-(\d{1,2})$').firstMatch(text);
    if (match == null) return null;
    final year = int.tryParse(match.group(1)!);
    final month = int.tryParse(match.group(2)!);
    if (year == null || month == null || month < 1 || month > 12) {
      return null;
    }
    return DateTime(year, month);
  }

  DateTime? _parsePointDate(Map<String, dynamic> row) {
    final dateText = row['date']?.toString();
    if (dateText != null && dateText.isNotEmpty) {
      final parsedDate = DateTime.tryParse(dateText);
      if (parsedDate != null) return parsedDate;
    }
    return _parseMonthValue(row['month']);
  }

  /// Fetches popularity data points, optionally filtered by [trackId].
  /// When [trackId] is null or empty, returns all rows.
  Future<List<ChartPoint>> getPopularityPoints(String trackId) async {
    try {
      final query = _client
          .from(_table)
          .select('track_id, date, month, score');

      final response = await query
          .order('month', ascending: true)
          .order('date', ascending: true);

      final list = response as List?;
      if (list == null) return [];

      final points = <ChartPoint>[];
      for (final e in list) {
        final map = e as Map<String, dynamic>;
        final rowTrackId = map['track_id']?.toString() ?? '';
        if (trackId.isNotEmpty && rowTrackId != trackId) continue;
        final pointDate = _parsePointDate(map);
        if (pointDate == null) continue;
        final val = map['score'];
        final value =
            val is num ? val.toDouble() : double.tryParse(val.toString()) ?? 0;
        points.add(ChartPoint(date: pointDate, amount: value));
      }
      points.sort((a, b) => a.date.compareTo(b.date));
      return points;
    } catch (e) {
      throw Exception('Failed to load popularity data: $e');
    }
  }
}
