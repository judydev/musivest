import '../../domain/entities/track.dart';
import '../../domain/entities/track_investment.dart';
import '../datasources/supabase_investment_datasource.dart';
import '../datasources/track_metadata_datasource.dart';

/// Repository for user investment operations.
class InvestmentRepository {
  InvestmentRepository({
    SupabaseInvestmentDatasource? datasource,
  }) : _datasource = datasource ?? SupabaseInvestmentDatasource();

  final SupabaseInvestmentDatasource _datasource;

  /// Fetches the current user's investments grouped by track.
  /// Merges with track metadata from assets for display.
  Future<List<TrackInvestments>> getUserTrackInvestments() async {
    final records = await _datasource.getUserInvestments();
    return _buildTrackInvestmentsFromRecords(records);
  }

  /// Fetches investments for a specific user, grouped by track.
  /// Merges with track metadata from assets for display.
  Future<List<TrackInvestments>> getTrackInvestmentsByUserId(String userId) async {
    final records = await _datasource.getInvestmentsByUserId(userId);
    return _buildTrackInvestmentsFromRecords(records);
  }

  Future<List<TrackInvestments>> _buildTrackInvestmentsFromRecords(
    List<UserInvestmentRecord> records,
  ) async {
    if (records.isEmpty) return [];

    final trackMetadata = await TrackMetadataDatasource.loadTrackMetadata();

    final byTrack = <String, List<UserInvestmentRecord>>{};
    for (final r in records) {
      byTrack.putIfAbsent(r.trackId, () => []).add(r);
    }

    final result = <TrackInvestments>[];
    for (final entry in byTrack.entries) {
      final trackId = entry.key;
      final items = entry.value;
      final track = trackMetadata[trackId] ??
          Track(
            id: trackId,
            artworkUrl: '',
            artistName: 'Unknown',
            trackName: trackId,
          );

      final trackInvestments = items.map((rec) {
        final signedAmount = rec.action == 'buy' ? rec.amount : -rec.amount;
        return TrackInvestment(
          id: rec.id,
          investmentAmount: signedAmount,
          investmentDate: rec.date,
        );
      }).toList();

      result.add(TrackInvestments(
        id: 'trackinv-$trackId',
        track: track,
        userId: records.first.userId,
        trackInvestments: trackInvestments,
      ));
    }

    result.sort((a, b) {
      final aLatest = a.trackInvestments
          .map((t) => t.investmentDate)
          .reduce((a, b) => a.isAfter(b) ? a : b);
      final bLatest = b.trackInvestments
          .map((t) => t.investmentDate)
          .reduce((a, b) => a.isAfter(b) ? a : b);
      return bLatest.compareTo(aLatest);
    });

    return result;
  }

  /// Records a buy or sell investment.
  Future<void> insertInvestment({
    required String trackId,
    required String action,
    required double amount,
  }) async {
    await _datasource.insertInvestment(
      trackId: trackId,
      action: action,
      amount: amount,
    );
  }
}
