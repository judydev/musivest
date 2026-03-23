import 'package:flutter/material.dart';
import 'package:musivest/features/account/presentation/profile_header.dart';
import 'package:musivest/features/auth/data/datasources/supabase_auth_provider.dart';
import 'package:musivest/features/auth/domain/entities/app_user.dart';
import 'package:musivest/features/community/data/repositories/follow_repository.dart';
import 'package:musivest/features/community/presentation/follow_button.dart';
import 'package:musivest/features/feed/presentation/feed_card.dart';
import 'package:musivest/features/investment/data/repositories/investment_repository.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';

class UserProfileBottomSheetView extends StatelessWidget {
  const UserProfileBottomSheetView({
    super.key,
    required this.user,
  });

  final AppUser user;

  static Future<ProfileStats> _loadProfileStats(AppUser user) async {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: null,
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder<ProfileStats>(
        future: _loadProfileStats(user),
        builder: (context, snapshot) {
          final stats = snapshot.data;
          return Column(
            children: [
              const SizedBox(height: 10),
              ProfileHeader(user: user, stats: stats),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FollowButton(userId: user.id),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: _InvestmentActivityTabContent(user: user),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Investment feed history: list of investment activities using FeedCard.
class _InvestmentActivityTabContent extends StatelessWidget {
  const _InvestmentActivityTabContent({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    if (!SupabaseAuthProvider.hasActiveSession) {
      return Center(
        child: Text(
          'Please log in first',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      );
    }

    return FutureBuilder<List<TrackInvestments>>(
      future: InvestmentRepository().getTrackInvestmentsByUserId(user.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Failed to load investments: ${snapshot.error}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          );
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return Center(
            child: Text(
              'No investments yet',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: items.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: FeedCard(trackInvestments: items[index]),
            );
          },
        );
      },
    );
  }
}
