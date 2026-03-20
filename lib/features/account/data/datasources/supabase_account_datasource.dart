import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase datasource for user_accounts table.
class SupabaseAccountDatasource {
  SupabaseAccountDatasource({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const _table = 'user_accounts';

  String? get _currentUserId => _client.auth.currentUser?.id;

  /// Returns the current user's account amount, or null if not authenticated or no account.
  Future<double?> getCurrentUserAmount() async {
    final userId = _currentUserId;
    if (userId == null) return null;

    final response = await _client
        .from(_table)
        .select('amount')
        .eq('user_id', userId)
        .maybeSingle();

    if (response == null) return null;
    final amount = response['amount'];
    if (amount == null) return null;
    return (amount is num) ? amount.toDouble() : double.tryParse(amount.toString());
  }
}
