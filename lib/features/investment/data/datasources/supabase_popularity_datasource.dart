import 'package:musivest/features/investment/presentation/line_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase datasource for temp_popularity table (chart data).
class SupabasePopularityDatasource {
  SupabasePopularityDatasource({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const _table = 'temp_popularity';

  DateTime? _parsePointDate(Map<String, dynamic> row) {
    final dateText = row['date']?.toString();
    if (dateText != null && dateText.isNotEmpty) {
      final parsedDate = DateTime.tryParse(dateText);
      if (parsedDate != null) return parsedDate;
    }
    return null;
  }

  /// Fetches popularity data points, optionally filtered by [trackId].
  /// When [trackId] is null or empty, returns all rows.
  Future<List<ChartPoint>> getPopularityPoints(String trackId) async {
    try {
      final query = _client
          .from(_table)
          .select('track_id, date, score');

      final response = await query.order('date', ascending: true);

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
