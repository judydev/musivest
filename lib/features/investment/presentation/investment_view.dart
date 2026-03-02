import 'package:flutter/material.dart';
import 'package:musivest/features/investment/presentation/line_chart.dart';
import 'package:musivest/features/investment/presentation/profile_score.dart';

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
        body: Column(
          children: [
            Container(
              height: 200,
              alignment: Alignment.center,
              child: const ProfileScore(score: '2.7'),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _TrackListTab(points: generatePoints()),
                  _MyAnalyticsTab(),
                  _TrackViewTab(),
                ],
              ),
            ),
          ],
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
  final List<ChartPoint> points;
  const _TrackListTab({required this.points});

  @override
  Widget build(BuildContext context) {
    return Center(child: LineChart(points: points));
  }
}

class _MyAnalyticsTab extends StatelessWidget {
  const _MyAnalyticsTab();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('My Analytics'));
  }
}

class _TrackViewTab extends StatelessWidget {
  const _TrackViewTab();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Track View'));
  }
}