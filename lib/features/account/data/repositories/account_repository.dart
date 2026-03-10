import '../datasources/supabase_account_datasource.dart';

/// Repository for user account operations.
class AccountRepository {
  AccountRepository({SupabaseAccountDatasource? datasource})
      : _datasource = datasource ?? SupabaseAccountDatasource();

  final SupabaseAccountDatasource _datasource;

  /// Returns the current user's available balance, or 0 if not found.
  Future<double> getAvailableAmount() async {
    final amount = await _datasource.getCurrentUserAmount();
    return amount ?? 0;
  }
}
