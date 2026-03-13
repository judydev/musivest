import 'package:flutter/material.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';
import 'package:musivest/features/account/presentation/wallet_value.dart';
import 'package:musivest/features/investment/data/cache/user_track_investments_cache.dart';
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
  const InvestmentMainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<TrackInvestments>>(
      future: UserTrackInvestmentsCache.instance.getOrFetch(),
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
        final list = snapshot.data ?? [];
        return _InvestmentMainPageContent(trackInvestmentsList: list);
      },
    );
  }
}

class _InvestmentMainPageContent extends StatefulWidget {
  const _InvestmentMainPageContent({required this.trackInvestmentsList});

  final List<TrackInvestments> trackInvestmentsList;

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

  void _onTrackTap(BuildContext context, TrackInvestments trackInvestments) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => _TrackViewPage(
          key: ValueKey(trackInvestments.id),
          trackInvestments: trackInvestments,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.trackInvestmentsList;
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

                  // Content zone for badges: from (padding + avatar + gap) to (width - padding)
                  final badgeZoneStart =
                      horizontalPadding + avatarDiameter + gapAfterAvatar;

                  // Three badges distributed evenly (by center)
                  const scoreBadgeSize = 72.0;

                  final scoreLeft =
                      badgeZoneStart - scoreBadgeSize;

                  // Vertical: avatar centered; badges in top / middle / lower third
                  final avatarTop =
                      (stackHeight - avatarDiameter) / 2;
                  const scoreTop = 20.0;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        top: avatarTop,
                        child: const ProfileAvatar(size: AvatarSize.large),
                      ),
                      Positioned(
                        left: scoreLeft,
                        top: scoreTop,
                        child: const ScoreBadge(score: '2.7'),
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
                    onTrackTap: _onTrackTap,
                  ),
                  _MyAnalyticsTab(trackInvestmentsList: list),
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
    required this.onTrackTap,
  });

  final List<TrackInvestments> trackInvestmentsList;
  final void Function(BuildContext context, TrackInvestments trackInvestments) onTrackTap;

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
          onTap: () => onTrackTap(context, trackInvestmentsList[index]),
        );
      },
    );
  }
}

class _TrackListCard extends StatelessWidget {
  const _TrackListCard({
    required this.trackInvestments,
    required this.onTap,
  });

  final TrackInvestments trackInvestments;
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
                            amount: _formatAmount(
                              trackInvestments.trackInvestments.fold<double>(
                                0,
                                (sum, ti) => sum + ti.investmentAmount,
                              ),
                            ),
                            percentChange: '+0%',
                          ),
                          ScoreBadge(score: '—', badgeSize: ScoreBadgeSize.medium),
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
  const _MyAnalyticsTab({required this.trackInvestmentsList});

  final List<TrackInvestments> trackInvestmentsList;

  @override
  Widget build(BuildContext context) {
    final totalAmount = trackInvestmentsList.fold<double>(
      0,
      (sum, t) => sum + t.trackInvestments.fold<double>(
        0,
        (s, ti) => s + ti.investmentAmount,
      ),
    );

    return FutureBuilder<List<ChartPoint>>(
      future: PopularityRepository().getAveragePopularityForCurrentUser(),
      builder: (context, snapshot) {
        final points = snapshot.data ?? [];
        String percentChangeStr = '—';
        if (points.length >= 2) {
          final first = points.first.amount;
          final last = points.last.amount;
          if (first != 0) {
            final pct = (last - first) / first * 100;
            percentChangeStr = '${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(2)}%';
          }
        }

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

class _TrackViewPage extends StatelessWidget {
  const _TrackViewPage({super.key, required this.trackInvestments});

  final TrackInvestments trackInvestments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final track = trackInvestments.track;
    final totalAmount = trackInvestments.trackInvestments.fold<double>(
      0,
      (sum, ti) => sum + ti.investmentAmount,
    );
    String formatAmount(double amount) {
      if (amount >= 1000) {
        final k = amount / 1000;
        return k == k.roundToDouble() ? '\$${k.toInt()}k' : '\$${k.toStringAsFixed(1)}k';
      }
      return '\$${amount.toStringAsFixed(0)}';
    }
    final amountStr = formatAmount(totalAmount);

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
                      ScoreBadge(score: '5.2', badgeSize: ScoreBadgeSize.medium),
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
                          amount: amountStr,
                          percentChange: '+75.09%',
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
                future: PopularityRepository().getPopularityPoints(track.id),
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
