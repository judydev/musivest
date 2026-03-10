import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase datasource for user investments.
/// Uses execute_user_investment RPC which atomically inserts investment and updates user_accounts.
class SupabaseInvestmentDatasource {
  SupabaseInvestmentDatasource({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Executes a buy or sell investment via RPC.
  /// Validates sufficient balance for buy, inserts into user_investments, updates user_accounts.
  /// Throws on insufficient funds or other failure.
  Future<void> insertInvestment({
    required String trackId,
    required String action,
    required double amount,
  }) async {
    if (_client.auth.currentUser == null) {
      throw Exception('Must be authenticated to invest');
    }
    if (action != 'buy' && action != 'sell') {
      throw Exception('Action must be "buy" or "sell"');
    }
    if (amount <= 0) {
      throw Exception('Amount must be positive');
    }

    await _client.rpc(
      'execute_user_investment',
      params: {
        'p_track_id': trackId,
        'p_action': action,
        'p_amount': amount,
      },
    );
  }
}
