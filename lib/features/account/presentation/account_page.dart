import 'package:flutter/material.dart';
import 'package:musivest/core/constants.dart';
import 'package:musivest/features/account/presentation/account_settings_page.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';
import 'package:musivest/features/account/presentation/profile_header.dart';
import 'package:musivest/features/auth/domain/entities/app_user.dart';
import 'package:musivest/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:musivest/features/auth/presentation/view/auth_view.dart';
import 'package:musivest/features/auth/presentation/viewmodel/auth_view_model.dart';
import 'package:musivest/features/community/data/repositories/follow_repository.dart';
import 'package:musivest/features/feed/presentation/feed_card.dart';
import 'package:musivest/features/investment/data/cache/tastemaker_scores_cache.dart';
import 'package:musivest/features/investment/data/repositories/investment_repository.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({
    super.key,
    required this.user,
    required this.authRepository,
  });

  final AppUser user;
  final IAuthRepository authRepository;

  @override
  Widget build(BuildContext context) {
    final isAnonymous = user.username == null || (user.username?.isEmpty ?? true);
    return isAnonymous
        ? _AnonymousAccountPrompt(authRepository: authRepository)
        : _SignedInAccountView(
            user: user,
            authRepository: authRepository,
          );
  }
}

class _AnonymousAccountPrompt extends StatelessWidget {
  const _AnonymousAccountPrompt({required this.authRepository});

  final IAuthRepository authRepository;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const ProfileAvatar(size: AvatarSize.medium),
            const SizedBox(height: 16),
            Text(
              'Anonymous user',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Sign in with email to save your data.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () => _openCreateAccount(context),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              icon: const Icon(Icons.email_outlined, size: 20),
              label: const Text('Create account with email'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () async => authRepository.signOutAnonymously(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text('Log out'),
            ),
          ],
        ),
      ),
    );
  }

  void _openCreateAccount(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Create account')),
          body: AuthView(
            linkAccountMode: true,
            showAnonymousSignin: true,
            viewModel: AuthViewModel(
              authRepository: authRepository,
              isLinkingAccount: true,
              onLinkSuccess: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ),
    );
  }
}

class _SignedInAccountView extends StatefulWidget {
  const _SignedInAccountView({
    required this.user,
    required this.authRepository,
  });

  final AppUser user;
  final IAuthRepository authRepository;

  @override
  State<_SignedInAccountView> createState() => _SignedInAccountViewState();
}

class _SignedInAccountViewState extends State<_SignedInAccountView> {
  late final Future<
      ({
        List<TrackInvestments> items,
        Map<String, int> investorCounts,
        int avgTastemakerScore,
        ProfileStats profileStats,
      })> _dataFuture = _loadAccountData();

  Future<
      ({
        List<TrackInvestments> items,
        Map<String, int> investorCounts,
        int avgTastemakerScore,
        ProfileStats profileStats,
      })> _loadAccountData() async {
    final tastemakerData = await TastemakerScoresCache.instance.getOrFetch();
    final allItems = tastemakerData.trackInvestmentsList;
    final items = allItems
        .where((ti) => ti.trackInvestments.isNotEmpty)
        .take(5)
        .toList();
    final trackIds = items.map((ti) => ti.track.id).toList();

    final investRepo = InvestmentRepository();
    final followRepo = FollowRepository();

    final results = await Future.wait([
      investRepo.getInvestorCountsByTrackIds(trackIds),
      investRepo.getInvestmentCountByUserId(widget.user.id),
      followRepo.getFollowerCount(widget.user.id),
    ]);
    final investorCounts = results[0] as Map<String, int>;
    final investmentCount = results[1] as int;
    final followerCount = results[2] as int;

    final scores = tastemakerData.scores;
    final avgTastemakerScore = scores.isEmpty
        ? defaultTastemakerScore
        : (scores.reduce((a, b) => a + b) / scores.length).round();

    final profileStats = ProfileStats(
      followers: followerCount,
      investments: investmentCount,
      investors: widget.user.isArtist ? 0 : null,
    );

    return (
      items: items,
      investorCounts: investorCounts,
      avgTastemakerScore: avgTastemakerScore,
      profileStats: profileStats,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<
        ({
          List<TrackInvestments> items,
          Map<String, int> investorCounts,
          int avgTastemakerScore,
          ProfileStats profileStats,
        })>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('My Account')),
            body: const Center(child: LinearProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('My Account')),
            body: Center(
              child: Text(
                'Failed to load investments: ${snapshot.error}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
              ),
            ),
          );
        }
        final data = snapshot.data;
        final items = data?.items ?? [];
        final investorCounts = data?.investorCounts ?? {};
        final avgTastemakerScore = data?.avgTastemakerScore ?? 0;
        final profileStats = data?.profileStats;
        return Scaffold(
          appBar: AppBar(
            title: const Text('My Account'),
            actions: [
              IconButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => AccountSettingsPage(
                      user: widget.user,
                      authRepository: widget.authRepository,
                    ),
                  ),
                ),
                icon: const Icon(Icons.settings),
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProfileHeader(
                user: widget.user,
                tastemakerScore: avgTastemakerScore,
                stats: profileStats,
              ),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Text(
                          'No investments yet',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final ti = items[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: FeedCard(
                              trackInvestments: ti,
                              investorCount: investorCounts[ti.track.id],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

