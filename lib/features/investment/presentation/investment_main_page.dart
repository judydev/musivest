import 'package:flutter/material.dart';
import 'package:musivest/core/theme.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';
import 'package:musivest/features/auth/domain/entities/app_user.dart';
import 'package:musivest/features/account/presentation/wallet_value.dart';
import 'package:musivest/features/investment/data/cache/tastemaker_scores_cache.dart';
import 'package:musivest/features/investment/data/repositories/popularity_repository.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';
import 'package:musivest/features/investment/presentation/investment_amount.dart';
import 'package:musivest/features/investment/presentation/line_chart.dart';
import 'package:musivest/features/investment/presentation/score_badge.dart';
import 'package:musivest/features/investment/presentation/track_artwork.dart';

String _formatAmount(double amount) {
  if (amount >= 1000) {
    final k = amount / 1000;
    return k == k.roundToDouble() ? '\$${k.toInt()}k' : '\$${k.toStringAsFixed(1)}k';
  }
  return '\$${amount.toStringAsFixed(2)}';
}

class InvestmentMainPage extends StatelessWidget {
  const InvestmentMainPage({super.key, required this.currentUser});

  final AppUser currentUser;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<TastemakerScoresResult>(
      future: TastemakerScoresCache.instance.getOrFetch(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: LinearProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text('Failed to load data: ${snapshot.error}'),
            ),
          );
        }
        final data = snapshot.data;
        final list = data?.trackInvestmentsList ?? [];
        final trackScores = data?.scores ?? [];
        final trackPercentChanges = data?.percentChanges ?? [];
        return _InvestmentMainPageContent(
          currentUser: currentUser,
          trackInvestmentsList: list,
          trackScores: trackScores,
          trackPercentChanges: trackPercentChanges,
        );
      },
    );
  }
}

class _InvestmentMainPageContent extends StatefulWidget {
  const _InvestmentMainPageContent({
    required this.currentUser,
    required this.trackInvestmentsList,
    required this.trackScores,
    required this.trackPercentChanges,
  });

  final AppUser currentUser;
  final List<TrackInvestments> trackInvestmentsList;
  final List<int> trackScores;
  final List<double> trackPercentChanges;

  @override
  State<_InvestmentMainPageContent> createState() => _InvestmentMainPageContentState();
}

class _InvestmentMainPageContentState extends State<_InvestmentMainPageContent>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.trackInvestmentsList;
    final trackScores = widget.trackScores;
    final trackPercentChanges = widget.trackPercentChanges;
    final avgScore = trackScores.isEmpty
      ? defaultTastemakerScore
      : (trackScores.reduce((a, b) => a + b) / trackScores.length).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Investment'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Track List'),
            Tab(text: 'My Analytics'),
          ],
        ),
      ),
      body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  height: 240,
                  width: double.infinity,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const horizontalPadding = 16.0;
                      const stackHeight = 240.0;

                      final avatarSize = AvatarSize.large;
                      final avatarDiameter = avatarSize.radius * 2; // 192
                      const gapAfterAvatar = 12.0;

                      final badgeZoneStart =
                          horizontalPadding + avatarDiameter + gapAfterAvatar;
                      const scoreBadgeSize = 72.0;
                      final scoreLeft = badgeZoneStart - scoreBadgeSize;
                      final avatarTop = (stackHeight - avatarDiameter) / 2;
                      const scoreTop = 20.0;

                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            top: avatarTop,
                            child: ProfileAvatar(
                              size: AvatarSize.large,
                              imageUrl: widget.currentUser.avatarUrl,
                            ),
                          ),
                          Positioned(
                            left: scoreLeft,
                            top: scoreTop,
                            child: ScoreBadge(score: avgScore),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _TrackListTab(
                        trackInvestmentsList: list,
                        trackScores: trackScores,
                        trackPercentChanges: trackPercentChanges,
                      ),
                      _MyAnalyticsTab(
                        trackInvestmentsList: list,
                        trackPercentChanges: trackPercentChanges,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
  }
}

class _TrackListTab extends StatelessWidget {
  const _TrackListTab({
    required this.trackInvestmentsList,
    required this.trackScores,
    required this.trackPercentChanges,
  });

  final List<TrackInvestments> trackInvestmentsList;
  final List<int> trackScores;
  final List<double> trackPercentChanges;

  void _onTrackTap(
    BuildContext context,
    TrackInvestments trackInvestments,
    int index,
  ) {
    final totalAmount = trackInvestments.trackInvestments.fold<double>(
      0,
      (sum, ti) => sum + ti.investmentAmount,
    );
    final percentChange =
        index < trackPercentChanges.length ? trackPercentChanges[index] : defaultPercentChange;
    final score = index < trackScores.length ? trackScores[index] : defaultTastemakerScore;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => _TrackDetailsView(
          key: ValueKey(trackInvestments.id),
          trackInvestments: trackInvestments,
          amount: totalAmount,
          percentChange: percentChange,
          score: score,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (trackInvestmentsList.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No investments yet',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: trackInvestmentsList.length,
      itemBuilder: (context, index) {
        return _TrackListCard(
          trackInvestments: trackInvestmentsList[index],
          score: index < trackScores.length ? trackScores[index] : defaultTastemakerScore,
          percentChange: index < trackPercentChanges.length
              ? trackPercentChanges[index]
              : defaultPercentChange,
          onTap: () => _onTrackTap(context, trackInvestmentsList[index], index),
        );
      },
    );
  }
}

class _TrackListCard extends StatelessWidget {
  const _TrackListCard({
    required this.trackInvestments,
    required this.score,
    required this.percentChange,
    required this.onTap,
  });

  final TrackInvestments trackInvestments;
  final int score;
  final double percentChange;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _ArtworkImage(
                  imageUrl: trackInvestments.track.artworkUrl,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      trackInvestments.track.trackName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      trackInvestments.track.artistName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          InvestmentAmount(
                            amount: trackInvestments.trackInvestments.fold<double>(
                              0,
                              (sum, ti) => sum + ti.investmentAmount,
                            ),
                            percentChange: percentChange,
                          ),
                          ScoreBadge(
                            score: score,
                            badgeSize: ScoreBadgeSize.medium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArtworkImage extends StatelessWidget {
  const _ArtworkImage({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    const double width = 96.0;
    const double height = 120.0;

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholderBox(context, width, height),
      );
    }
    return _placeholderBox(context, width, height);
  }

  Widget _placeholderBox(BuildContext context, double width, double height) {
    return Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.music_note,
        size: 40,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _MyAnalyticsTab extends StatelessWidget {
  const _MyAnalyticsTab({
    required this.trackInvestmentsList,
    required this.trackPercentChanges,
  });

  final List<TrackInvestments> trackInvestmentsList;
  final List<double> trackPercentChanges;

  @override
  Widget build(BuildContext context) {
    final totalAmount = trackInvestmentsList.fold<double>(
      0,
      (sum, t) => sum + t.trackInvestments.fold<double>(
        0,
        (s, ti) => s + ti.investmentAmount,
      ),
    );

    final avgPercentChange = trackPercentChanges.isEmpty
        ? defaultPercentChange
        : trackPercentChanges.reduce((a, b) => a + b) / trackPercentChanges.length;
    final percentChangeStr = trackPercentChanges.isEmpty
        ? '—'
        : '${avgPercentChange >= 0 ? '+' : ''}${avgPercentChange.toStringAsFixed(2)}%';

    return FutureBuilder<List<ChartPoint>>(
      future: PopularityRepository().getAveragePopularityForCurrentUser(),
      builder: (context, snapshot) {
        final points = snapshot.data ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(
              child: WalletValue(
                amount: _formatAmount(totalAmount),
                percentChange: percentChangeStr,
              ),
            ),
            Expanded(
              child: LineChart(
                title: 'Monthly Popularity Percentage Change\n(investments made by user)',
                points: points,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TrackDetailsView extends StatelessWidget {
  const _TrackDetailsView({
    super.key,
    required this.trackInvestments,
    required this.amount,
    required this.percentChange,
    required this.score,
  });

  final TrackInvestments trackInvestments;
  final double amount;
  final double percentChange;
  final int score;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final track = trackInvestments.track;

    return Scaffold(
      appBar: AppBar(
        title: Text(track.trackName),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                TrackArtwork(
                  imageUrl: track.artworkUrl,
                  size: TrackArtworkSize.large,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      ScoreBadge(score: score, badgeSize: ScoreBadgeSize.medium),
                      Text(
                        track.trackName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        track.artistName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: InvestmentAmount(
                          amount: amount,
                          percentChange: percentChange,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: FutureBuilder<List<ChartPoint>>(
                future: PopularityRepository().getTrackPopularityPoints(track.id),
                builder: (context, snapshot) {
                  final points = snapshot.data ?? [];
                  return LayoutBuilder(
                    builder: (context, constraints) => LineChart(
                      title: 'Monthly Popularity Percentage Change',
                      points: points,
                      height: constraints.maxHeight,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}
