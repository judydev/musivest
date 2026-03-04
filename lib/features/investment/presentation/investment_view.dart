import 'package:flutter/material.dart';
import 'package:musivest/core/widgets/dropdown.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';
import 'package:musivest/features/account/presentation/wallet_badge.dart';
// import 'package:musivest/features/community/presentation/rank_badge.dart';
import 'package:musivest/features/investment/data/fakedata.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';
import 'package:musivest/features/investment/presentation/investment_summary.dart';
import 'package:musivest/features/investment/presentation/line_chart.dart';
import 'package:musivest/features/investment/presentation/score_badge.dart';

class InvestmentView extends StatefulWidget {
  const InvestmentView({super.key});

  @override
  State<InvestmentView> createState() => _InvestmentViewState();
}

class _InvestmentViewState extends State<InvestmentView> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  TrackInvestments? _selectedTrackForDetail;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _selectedTrackForDetail = fakeTrackInvestmentsList.first;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onTrackTap(TrackInvestments trackInvestments) {
    setState(() {
      _selectedTrackForDetail = trackInvestments;
    });
    _tabController.animateTo(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Investment'),
        bottom: TabBar(
          controller: _tabController,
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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const horizontalPadding = 16.0;
                  const stackHeight = 240.0;

                  final width = constraints.maxWidth;
                  final avatarSize = AvatarSize.large;
                  final avatarDiameter = avatarSize.radius * 2; // 192
                  const gapAfterAvatar = 12.0;

                  // Content zone for badges: from (padding + avatar + gap) to (width - padding)
                  final badgeZoneStart =
                      horizontalPadding + avatarDiameter + gapAfterAvatar;
                  final badgeZoneEnd = width - horizontalPadding;
                  final badgeZoneWidth = badgeZoneEnd - badgeZoneStart;

                  // Three badges distributed evenly (by center)
                  const scoreBadgeSize = 72.0;
                  const walletBadgeWidth = 100.0; // approximate pill width
                  // const rankBadgeSize = 96.0; // diameter

                  final segmentWidth = badgeZoneWidth / 3;
                  final scoreLeft =
                      badgeZoneStart - scoreBadgeSize;
                  final walletLeft =
                      badgeZoneStart + segmentWidth * 1.5 - walletBadgeWidth;
                  // final rankLeft =
                  //     badgeZoneStart + segmentWidth * 2.5 - rankBadgeSize / 2;

                  // Vertical: avatar centered; badges in top / middle / lower third
                  final avatarTop =
                      (stackHeight - avatarDiameter) / 2;
                  const scoreTop = 20.0;
                  const walletTop = 80.0;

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
                      Positioned(
                        left: walletLeft,
                        top: walletTop,
                        child: const WalletBadge(
                          amount: r'$1.1k',
                          percentChange: '+75.06%',
                        ),
                      ),
                      // Positioned(
                      //   left: rankLeft,
                      //   bottom: avatarTop,
                      //   child: const RankBadge(rank: 10),
                      // ),
                    ],
                  );
                },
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
                controller: _tabController,
                children: [
                  _TrackListTab(
                    trackInvestmentsList: fakeTrackInvestmentsList,
                    onTrackTap: _onTrackTap,
                  ),
                  _MyAnalyticsTab(points: generatePoints()),
                  _TrackViewTab(
                    trackInvestments: _selectedTrackForDetail ?? fakeTrackInvestmentsList.first,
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
  const _TrackListTab({
    required this.trackInvestmentsList,
    required this.onTrackTap,
  });

  final List<TrackInvestments> trackInvestmentsList;
  final ValueChanged<TrackInvestments> onTrackTap;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: trackInvestmentsList.length,
      itemBuilder: (context, index) {
        return _TrackListCard(
          trackInvestments: trackInvestmentsList[index],
          onTap: () => onTrackTap(trackInvestmentsList[index]),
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
                      trackInvestments.track.name,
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
                          InvestmentSummary(amount: r'$1.1k', percentChange: '+75.06%'),
                          ScoreBadge(score: '2.7', badgeSize: ScoreBadgeSize.medium),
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
  final List<ChartPoint> points;
  const _MyAnalyticsTab({required this.points});

  @override
  Widget build(BuildContext context) {
    return Center(child: LineChart(points: points));
  }
}

class _TrackViewTab extends StatelessWidget {
  const _TrackViewTab({required this.trackInvestments});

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _TrackArtwork(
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
                    track.name,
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
                    child: InvestmentSummary(
                      amount: amountStr,
                      percentChange: '+75.06%',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => LineChart(
              points: generatePoints(),
              height: constraints.maxHeight,
            ),
          ),
        ),
      ],
    );
  }
}

enum TrackArtworkSize {
  large(200),
  medium(120);

  const TrackArtworkSize(this.width);

  final double width;

  /// 4:5 width to height ratio.
  double get height => width * 5 / 4;
}

class _TrackArtwork extends StatelessWidget {
  const _TrackArtwork({
    this.imageUrl,
    this.size = TrackArtworkSize.medium,
  });

  final String? imageUrl;
  final TrackArtworkSize size;

  @override
  Widget build(BuildContext context) {
    final w = size.width;
    final h = size.height;
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        width: w,
        height: h,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(context, w, h),
      );
    }
    return _placeholder(context, w, h);
  }

  Widget _placeholder(BuildContext context, double width, double height) {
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
