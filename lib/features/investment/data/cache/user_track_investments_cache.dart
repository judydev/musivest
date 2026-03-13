import 'package:musivest/core/cache/cache_manager.dart';
import 'package:musivest/features/investment/data/repositories/investment_repository.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Caches the current user's track investments. Invalidate after buy/sell.
class UserTrackInvestmentsCache {
  UserTrackInvestmentsCache._({
    CacheManager<List<TrackInvestments>>? cacheManager,
    InvestmentRepository? investmentRepository,
  })  : _cache = cacheManager ?? CacheManager<List<TrackInvestments>>(),
        _repository = investmentRepository ?? InvestmentRepository();

  /// Shared instance for app-wide caching.
  static final UserTrackInvestmentsCache instance = UserTrackInvestmentsCache._();

  final CacheManager<List<TrackInvestments>> _cache;
  final InvestmentRepository _repository;

  static const _defaultTtl = Duration(minutes: 5);

  /// Returns cached investments if valid, otherwise fetches from the repository.
  Future<List<TrackInvestments>> getOrFetch({Duration? ttl}) async {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    return _cache.getOrFetch(
      userId,
      () => _repository.getTrackInvestmentsByUserId(null),
      ttl: ttl ?? _defaultTtl,
    );
  }

  /// Clears the cache. Call after insertInvestment (buy/sell) so the next
  /// getOrFetch returns fresh data.
  void invalidate() {
    _cache.invalidate();
  }
}
