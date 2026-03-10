import '../datasources/supabase_investment_datasource.dart';

/// Repository for user investment operations.
class InvestmentRepository {
  InvestmentRepository({SupabaseInvestmentDatasource? datasource})
      : _datasource = datasource ?? SupabaseInvestmentDatasource();

  final SupabaseInvestmentDatasource _datasource;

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
