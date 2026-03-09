import 'package:flutter/material.dart';
import 'package:musivest/features/account/presentation/profile_header.dart';
import 'package:musivest/features/auth/domain/entities/app_user.dart';
import 'package:musivest/features/community/presentation/follow_button.dart';
import 'package:musivest/features/feed/presentation/feed_card.dart';
import 'package:musivest/features/investment/presentation/invest_button.dart';
import 'package:musivest/features/investment/presentation/line_chart.dart';
import 'package:musivest/features/investment/data/fakedata.dart';

class UserProfileBottomSheetView extends StatelessWidget {
  const UserProfileBottomSheetView({
    super.key,
    required this.user,
    this.bundle,
  });

  final AppUser user;
  final FakeDataBundle? bundle;

  @override
  Widget build(BuildContext context) {
    if (bundle == null) {
      return FutureBuilder<FakeDataBundle>(
        future: loadFakeDataBundle(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return UserProfileBottomSheetView(
            user: user,
            bundle: snapshot.data,
          );
        },
      );
    }

    const tabLength = 3;

    const tabBar = TabBar(
      tabs: [
        Tab(icon: Icon(Icons.trending_up)),
        Tab(icon: Icon(Icons.grid_view)),
        Tab(icon: Icon(Icons.multitrack_audio)),
      ],
    );

    final tabBarView = TabBarView(
      children: [
        const _InvestmentsTabContent(),
        _InvestmentActivityTabContent(user: user, bundle: bundle),
        _PersonalFeedTabContent(bundle: bundle),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        leading: null,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          ProfileHeader(user: user),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              const InvestButton(),
              const SizedBox(width: 12),
              FollowButton(userId: user.id),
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
                '+75.01%',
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

/// Grid tab showing investment activities of the current user, using FeedCard.
class _InvestmentActivityTabContent extends StatelessWidget {
  const _InvestmentActivityTabContent({required this.user, this.bundle});

  final AppUser user;
  final FakeDataBundle? bundle;

  @override
  Widget build(BuildContext context) {
    if (bundle == null) {
      return const SizedBox.shrink();
    }
    final trackInvestments = bundle!.trackInvestmentsList
        .where((ti) => ti.userId == user.id && ti.trackInvestments.isNotEmpty)
        .toList();
    final items = trackInvestments.isEmpty ? bundle!.myTrackInvestments : trackInvestments;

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
  }
}

/// Feed tab showing works in descending order as cards.
class _PersonalFeedTabContent extends StatelessWidget {
  const _PersonalFeedTabContent({this.bundle});

  final FakeDataBundle? bundle;

  @override
  Widget build(BuildContext context) {
    if (bundle == null) {
      return const SizedBox.shrink();
    }
    final worksDescending = bundle!.trackInvestmentsList.reversed.toList();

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
