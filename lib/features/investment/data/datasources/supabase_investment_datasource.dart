import 'package:supabase_flutter/supabase_flutter.dart';

/// Raw user investment record from the database.
class UserInvestmentRecord {
  UserInvestmentRecord({
    required this.id,
    required this.userId,
    required this.trackId,
    required this.action,
    required this.amount,
    required this.date,
  });

  final String id;
  final String userId;
  final String trackId;
  final String action;
  final double amount;
  final DateTime date;

  factory UserInvestmentRecord.fromJson(Map<String, dynamic> json) {
    final amount = json['amount'];
    final amountNum = amount is num ? amount.toDouble() : double.tryParse(amount.toString()) ?? 0;
    final dateStr = json['date']?.toString();
    final date = dateStr != null ? DateTime.tryParse(dateStr) : null;
    return UserInvestmentRecord(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      trackId: json['track_id']?.toString() ?? '',
      action: json['action']?.toString() ?? 'buy',
      amount: amountNum,
      date: date ?? DateTime.now(),
    );
  }
}

/// Supabase datasource for user investments.
/// Uses execute_user_investment RPC which atomically inserts investment and updates user_accounts.
class SupabaseInvestmentDatasource {
  SupabaseInvestmentDatasource({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const _table = 'user_investments';

  String? get _currentUserId => _client.auth.currentUser?.id;

  /// Fetches all investment records for the current user.
  Future<List<UserInvestmentRecord>> getUserInvestments() async {
    final userId = _currentUserId;
    if (userId == null) return [];
    return getInvestmentsByUserId(userId);
  }

  /// Fetches all investment records for a specific user.
  Future<List<UserInvestmentRecord>> getInvestmentsByUserId(String userId) async {
    if (userId.isEmpty) return [];

    final response = await _client
        .from(_table)
        .select('id, user_id, track_id, action, amount, date')
        .eq('user_id', userId)
        .order('date', ascending: false);

    final list = response as List?;
    if (list == null) return [];
    return list
        .map((e) => UserInvestmentRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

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
