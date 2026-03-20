import 'package:musivest/features/investment/presentation/line_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase datasource for temp_popularity table (chart data).
class SupabasePopularityDatasource {
  SupabasePopularityDatasource({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const _table = 'temp_popularity';

  /// Fetches popularity data points, optionally filtered by [trackId].
  /// When [trackId] is null or empty, returns all rows.
  Future<List<ChartPoint>> getPopularityPoints(String trackId) async {
    try {
      var query = _client.from(_table).select('track_id, date, month, score').eq('track_id', trackId);

      final response = await query.order('date', ascending: true);

      final list = response as List?;
      if (list == null) return [];

      return list.map((e) {
        final map = e as Map<String, dynamic>;
        final dateStr = map['date']?.toString();
        final date = dateStr != null ? DateTime.tryParse(dateStr) : null;
        final val = map['score'];
        final value = val is num ? val.toDouble() : double.tryParse(val.toString()) ?? 0;
        return ChartPoint(
          date: date ?? DateTime.now(),
          amount: value,
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to load popularity data: $e');
    }
  }
}
