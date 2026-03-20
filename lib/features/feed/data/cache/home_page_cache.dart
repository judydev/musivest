import 'dart:math';

import 'package:musivest/core/cache/cache_manager.dart';
import 'package:musivest/features/auth/domain/entities/app_user.dart';
import 'package:musivest/features/community/data/repositories/follow_repository.dart';
import 'package:musivest/features/investment/data/fakedata.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Caches home page data (bundle + mutual connections). Uses LRU eviction.
class HomePageCache {
  HomePageCache._({
    CacheManager<({FakeDataBundle bundle, List<AppUser> mutualConnections})>?
        cache,
    FollowRepository? followRepository,
  })  : _cache = cache ??
            CacheManager<({FakeDataBundle bundle, List<AppUser> mutualConnections})>(
              maxSize: 10,
            ),
        _followRepository = followRepository ?? FollowRepository();

  static final HomePageCache instance = HomePageCache._();

  final CacheManager<({FakeDataBundle bundle, List<AppUser> mutualConnections})>
      _cache;
  final FollowRepository _followRepository;

  static const _defaultTtl = Duration(minutes: 5);

  /// Returns cached home data if valid, otherwise fetches.
  Future<({FakeDataBundle bundle, List<AppUser> mutualConnections})> getOrFetch({
    Duration? ttl,
  }) async {
    final userId =
        Supabase.instance.client.auth.currentUser?.id ?? '';
    final key = 'home:$userId';

    return _cache.getOrFetch(
      key,
      () async {
        final results = await Future.wait([
          loadFakeDataBundle(),
          _followRepository.getMutualConnections(),
        ]);
        final bundle = results[0] as FakeDataBundle;
        final shuffledTracks = List<TrackInvestments>.from(bundle.trackInvestmentsList)
          ..shuffle(Random());
        return (
          bundle: FakeDataBundle(
            fakeUsers: bundle.fakeUsers,
            fakeArtists: bundle.fakeArtists,
            fakeWorks: bundle.fakeWorks,
            trackInvestmentsList: shuffledTracks,
          ),
          mutualConnections: results[1] as List<AppUser>,
        );
      },
      ttl: ttl ?? _defaultTtl,
    );
  }

  /// Forces a refresh and updates the cache.
  Future<({FakeDataBundle bundle, List<AppUser> mutualConnections})> refresh() async {
    final userId =
        Supabase.instance.client.auth.currentUser?.id ?? '';
    _cache.invalidate('home:$userId');
    return getOrFetch();
  }

  void invalidate() {
    _cache.invalidate();
  }
}
