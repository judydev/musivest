import 'package:flutter/material.dart';
import 'package:musivest/features/account/presentation/profile_header.dart';
import 'package:musivest/features/auth/data/datasources/supabase_auth_provider.dart';
import 'package:musivest/features/auth/domain/entities/app_user.dart';
import 'package:musivest/features/community/data/repositories/follow_repository.dart';
import 'package:musivest/features/community/presentation/follow_button.dart';
import 'package:musivest/features/feed/presentation/feed_card.dart';
import 'package:musivest/features/investment/data/repositories/investment_repository.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';

Future<ProfileStats> _loadUserProfileStats(AppUser user) async {
  final followRepo = FollowRepository();
  final investRepo = InvestmentRepository();
  final results = await Future.wait<int>([
    followRepo.getFollowerCount(user.id),
    investRepo.getInvestmentCountByUserId(user.id),
  ]);
  return ProfileStats(
    followers: results[0],
    investments: results[1],
    investors: user.isArtist ? 0 : null,
  );
}

class UserProfileBottomSheetView extends StatefulWidget {
  const UserProfileBottomSheetView({
    super.key,
    required this.user,
  });

  final AppUser user;

  @override
  State<UserProfileBottomSheetView> createState() =>
      _UserProfileBottomSheetViewState();
}

class _UserProfileBottomSheetViewState extends State<UserProfileBottomSheetView> {
  late Future<ProfileStats> _statsFuture;
  Future<List<TrackInvestments>>? _investmentsFuture;

  @override
  void initState() {
    super.initState();
    _assignFutures();
  }

  void _assignFutures() {
    _statsFuture = _loadUserProfileStats(widget.user);
    _investmentsFuture = SupabaseAuthProvider.hasActiveSession
        ? InvestmentRepository().getTrackInvestmentsByUserId(widget.user.id)
        : null;
  }

  Future<void> _onRefresh() async {
    setState(_assignFutures);
    await _statsFuture;
    final inv = _investmentsFuture;
    if (inv != null) await inv;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: null,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          FutureBuilder<ProfileStats>(
            future: _statsFuture,
            builder: (context, snapshot) {
              return ProfileHeader(
                user: widget.user,
                stats: snapshot.data,
              );
            },
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FollowButton(userId: widget.user.id),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: _InvestmentList(
                investmentsFuture: _investmentsFuture,
                onRefresh: _onRefresh,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InvestmentList extends StatelessWidget {
  const _InvestmentList({
    required this.investmentsFuture,
    required this.onRefresh,
  });

  final Future<List<TrackInvestments>>? investmentsFuture;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (investmentsFuture == null) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.25,
            ),
            Center(
              child: Text(
                'Please log in first',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
          ],
        ),
      );
    }

    return FutureBuilder<List<TrackInvestments>>(
      future: investmentsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.2,
                ),
                Center(
                  child: Text(
                    'Failed to load investments: ${snapshot.error}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                  ),
                ),
              ],
            ),
          );
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.25,
                ),
                Center(
                  child: Text(
                    'No investments yet',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: items.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: FeedCard(trackInvestments: items[index]),
              );
            },
          ),
        );
      },
    );
  }
}
