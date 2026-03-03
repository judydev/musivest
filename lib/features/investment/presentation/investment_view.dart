import 'package:flutter/material.dart';
import 'package:musivest/core/widgets/dropdown.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';
import 'package:musivest/features/account/presentation/wallet_badge.dart';
import 'package:musivest/features/community/presentation/rank_badge.dart';
import 'package:musivest/features/investment/data/fakedata.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';
import 'package:musivest/features/investment/presentation/investment_card.dart';
import 'package:musivest/features/investment/presentation/line_chart.dart';
import 'package:musivest/features/investment/presentation/score_badge.dart';

class InvestmentView extends StatelessWidget {
  const InvestmentView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Investment'),
          bottom: TabBar(
            tabs: const [
              Tab(text: 'Track List'),
              Tab(text: 'My Analytics'),
              Tab(text: 'Track View'),
            ],
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              SizedBox(
                height: 240,
                width: double.infinity,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Large profile picture on the left, vertically centered.
                    Positioned(
                      left: 0,
                      top: 40,
                      child: const ProfileAvatar(size: AvatarSize.large),
                    ),
                    // Score badge (2.7): top-right, overlapping the profile circle.
                    const Positioned(
                      left: 130,
                      top: 20,
                      child: ScoreBadge(score: '2.7'),
                    ),
                    // Wallet badge: right of profile, vertically centered with circle.
                    const Positioned(
                      left: 180,
                      top: 80,
                      child: WalletBadge(
                        amount: r'$1.1k',
                        percentChange: '+75.06%',
                      ),
                    ),
                    // Rank badge: below wallet, diagonal offset, lower half.
                    const Positioned(
                      left: 280,
                      top: 130,
                      child: RankBadge(rank: 10),
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Dropdown(
                  items: const ['weekly', 'monthly', 'quarterly'],
                  onChanged: (value) {},
                  value: 'monthly',
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _TrackListTab(trackInvestmentsList: fakeTrackInvestmentsList),
                    _MyAnalyticsTab(points: generatePoints()),
                    _TrackViewTab(),
                  ],
                ),
              ),
            ],
          ),
        )
      ),
    );
  }
}

List<ChartPoint> generatePoints() {
  return [
    ChartPoint(date: DateTime.now(), amount: 100),
    ChartPoint(date: DateTime.now().add(const Duration(days: 1)), amount: 400),
    ChartPoint(date: DateTime.now().add(const Duration(days: 2)), amount: 200),
    ChartPoint(date: DateTime.now().add(const Duration(days: 3)), amount: 400),
    ChartPoint(date: DateTime.now().add(const Duration(days: 4)), amount: 500),
    ChartPoint(date: DateTime.now().add(const Duration(days: 5)), amount: 100),
  ];
}

class _TrackListTab extends StatelessWidget {
  final List<TrackInvestments> trackInvestmentsList;
  const _TrackListTab({required this.trackInvestmentsList});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: trackInvestmentsList.length,
      itemBuilder: (context, index) {
        return InvestmentCard(trackInvestments: trackInvestmentsList[index]);
      },
    );
  }
}

class _MyAnalyticsTab extends StatelessWidget {
  final List<ChartPoint> points;
  const _MyAnalyticsTab({required this.points});

  @override
  Widget build(BuildContext context) {
    return Center(child: LineChart(points: points));
  }
}

class _TrackViewTab extends StatelessWidget {
  const _TrackViewTab();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Track View'));
  }
}