import 'package:flutter/material.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';
import 'package:musivest/features/auth/domain/entities/app_user.dart';
import 'package:musivest/features/feed/presentation/feed_card.dart';
import 'package:musivest/features/investment/presentation/score_badge.dart';
import 'package:musivest/features/investment/presentation/line_chart.dart';
import 'package:musivest/features/investment/data/fakedata.dart';

class UserProfileView extends StatelessWidget {
  final AppUser user;
  const UserProfileView({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    const tabLength = 3;

    const tabBar = TabBar(
      tabs: [
        Tab(icon: Icon(Icons.trending_up)),
        Tab(icon: Icon(Icons.grid_view)),
        Tab(icon: Icon(Icons.multitrack_audio)),
      ],
    );

    const tabBarView = TabBarView(
      children: [
        _InvestmentsTabContent(),
        Center(child: Text('Grids tab')),
        _FeedTab(),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(user.name ?? ''),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Row(
            children: [
              // Profile avatar on the left
              const SizedBox(width: 16),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  const ProfileAvatar(size: AvatarSize.medium),
                  Positioned(
                    right: 0,
                    child: ScoreBadge(score: '2.7', badgeSize: ScoreBadgeSize.small),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Artist name on top
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Text(
                        user.name ?? '',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Row with three columns: followers, investments, investors
                    const Row(
                      children: [
                        Expanded(
                          child: _ProfileStat(value: '0', label: 'Followers'),
                        ),
                        Expanded(
                          child: _ProfileStat(value: '0', label: 'Investments'),
                        ),
                        Expanded(
                          child: _ProfileStat(value: '0', label: 'Investors'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Compose the tab view inside a DefaultTabController and let it
          // take up the remaining vertical space.
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: DefaultTabController(
                length: tabLength,
                child: Column(
                  children: [
                    tabBar,
                    Expanded(
                      child: tabBarView,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// Investments tab content: top row (percent change, amount), bottom line chart.
class _InvestmentsTabContent extends StatelessWidget {
  const _InvestmentsTabContent();

  List<ChartPoint> _mockPoints() {
    final now = DateTime.now();
    return [
      ChartPoint(date: now.subtract(const Duration(days: 4)), amount: 100),
      ChartPoint(date: now.subtract(const Duration(days: 3)), amount: 220),
      ChartPoint(date: now.subtract(const Duration(days: 2)), amount: 180),
      ChartPoint(date: now.subtract(const Duration(days: 1)), amount: 320),
      ChartPoint(date: now, amount: 280),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final points = _mockPoints();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '+75.06%',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF0D9488),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                r'$1.1k',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LineChart(points: points, height: double.infinity),
          ),
        ),
      ],
    );
  }
}

/// Feed tab showing works in descending order as cards.
class _FeedTab extends StatelessWidget {
  const _FeedTab();

  @override
  Widget build(BuildContext context) {
    // Simple descending order by list index: newest first.
    final worksDescending = fakeTrackInvestmentsList.reversed.toList();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: worksDescending.length,
      itemBuilder: (context, index) {
        final trackInvestments = worksDescending[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: FeedCard(trackInvestments: trackInvestments),
        );
      },
    );
  }
}
