import 'package:flutter/material.dart';
// import 'package:musivest/core/widgets/dropdown.dart';
// import 'package:musivest/core/widgets/search_button.dart';
import 'package:musivest/features/account/presentation/user_profile_bottom_sheet_view.dart';
import 'package:musivest/features/auth/data/datasources/supabase_auth_provider.dart';
import 'package:musivest/features/auth/domain/entities/app_user.dart';
// import 'package:musivest/features/charts/data/repositories/charts_repository.dart';
import 'package:musivest/core/constants.dart';
import 'package:musivest/features/community/data/repositories/follow_repository.dart';
import 'package:musivest/features/investment/data/cache/tastemaker_scores_cache.dart';
import 'package:musivest/features/investment/data/fakedata.dart';
import 'package:musivest/features/investment/data/repositories/investment_repository.dart';
import 'package:musivest/features/investment/data/repositories/popularity_repository.dart';
import 'package:musivest/features/investment/presentation/score_badge.dart';

class CommunityPage extends StatelessWidget {
  const CommunityPage({super.key});

  static const List<Tab> tabs = [
    Tab(text: 'Tastemakers'),
    // Tab(text: 'Works'),
    // Tab(text: 'Artists'),
  ];

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FakeDataBundle>(
      future: loadFakeDataBundle(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final bundle = snapshot.data;
        if (bundle == null) {
          return Scaffold(
            body: Center(
              child: Text('Failed to load data: ${snapshot.error}'),
            ),
          );
        }
        return DefaultTabController(
          length: tabs.length,
          child: Scaffold(
            appBar: AppBar(
              title: const TabBar(
                tabs: tabs,
              ),
            ),
            body: TabBarView(
              children: [
                _TastemakersTab(bundle: bundle),
                // _WorksTab(bundle: bundle),
                // _ArtistsTab(bundle: bundle),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Base one-row list tile: rank, leading widget, expanded content, percent change, optional trailing.
class _CommunityListTile extends StatelessWidget {
  const _CommunityListTile({
    required this.rank,
    required this.leading,
    required this.content,
    required this.percentChange,
    this.trailing,
    // this.trailingStyle,
  });

  final int rank;
  final Widget leading;
  final Widget content;
  final String percentChange;
  final Widget? trailing;
  // final TextStyle? trailingStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percentStyle = percentChange == '—'
        ? theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          )
        : TextStyle(
            color: percentChange.startsWith('+') ? Colors.green : Colors.red,
            fontWeight: FontWeight.w500,
          );

    return Row(
      children: [
        Text('$rank', style: theme.textTheme.titleMedium),
        const SizedBox(width: 16),
        leading,
        const SizedBox(width: 12),
        Expanded(child: content),
        Text(percentChange, style: percentStyle),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}

/// One-row list tile: rank, avatar, name, percent change, score badge.
class _TastemakerListTile extends StatelessWidget {
  const _TastemakerListTile({
    required this.rank,
    required this.name,
    required this.percentChange,
    required this.score,
    this.avatarUrl,
    this.onTap,
  });

  final int rank;
  final String? avatarUrl;
  final String name;
  final String percentChange;
  final int score;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasAvatar = avatarUrl != null && avatarUrl!.isNotEmpty;
    final tile = _CommunityListTile(
      rank: rank,
      leading: hasAvatar
          ? CircleAvatar(
              radius: 18,
              backgroundImage: NetworkImage(avatarUrl!),
            )
          : CircleAvatar(
              radius: 18,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
      content: Text(
        name,
        style: Theme.of(context).textTheme.bodyLarge,
        overflow: TextOverflow.ellipsis,
      ),
      percentChange: percentChange,
      trailing: ScoreBadge(score: score, badgeSize: ScoreBadgeSize.small),
    );
    if (onTap == null) return tile;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: tile,
      ), 
    );
  }
}

/// One-row list tile for Works tab: order number, artwork, track name, artist name, percent change.
// class _TrackListTile extends StatelessWidget {
//   const _TrackListTile({
//     required this.rank,
//     required this.artworkUrl,
//     required this.trackName,
//     required this.artistName,
//     required this.percentChange,
//   });

//   final int rank;
//   final String artworkUrl;
//   final String trackName;
//   final String artistName;
//   final String percentChange;

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     return _CommunityListTile(
//       rank: rank,
//       leading: ClipRRect(
//         borderRadius: BorderRadius.circular(6),
//         child: Image.network(
//           artworkUrl,
//           width: 48,
//           height: 48,
//           fit: BoxFit.cover,
//           errorBuilder: (_, _, _) => Container(
//             width: 48,
//             height: 48,
//             color: theme.colorScheme.surfaceContainerHighest,
//             child: Icon(Icons.music_note, color: theme.colorScheme.onSurfaceVariant),
//           ),
//         ),
//       ),
//       content: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(
//             trackName,
//             style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//           Text(
//             artistName,
//             style: theme.textTheme.bodySmall?.copyWith(
//               color: theme.colorScheme.onSurfaceVariant,
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ],
//       ),
//       percentChange: percentChange,
//     );
//   }
// }

/// One-row list tile for chart entries: rank, artwork, track, artist, play count.
// class _ChartTrackListTile extends StatelessWidget {
//   const _ChartTrackListTile({
//     required this.rank,
//     required this.artworkUrl,
//     required this.trackName,
//     required this.artistName,
//     required this.playCount,
//   });

//   final int rank;
//   final String artworkUrl;
//   final String trackName;
//   final String artistName;
//   final int playCount;

//   static String _formatPlayCount(int n) {
//     if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
//     if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
//     return n.toString();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     return _CommunityListTile(
//       rank: rank,
//       leading: ClipRRect(
//         borderRadius: BorderRadius.circular(6),
//         child: artworkUrl.isNotEmpty
//             ? Image.network(
//                 artworkUrl,
//                 width: 48,
//                 height: 48,
//                 fit: BoxFit.cover,
//                 errorBuilder: (_, _, _) => _placeholder(theme),
//               )
//             : _placeholder(theme),
//       ),
//       content: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(
//             trackName,
//             style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//           Text(
//             artistName,
//             style: theme.textTheme.bodySmall?.copyWith(
//               color: theme.colorScheme.onSurfaceVariant,
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ],
//       ),
//       percentChange: '${_formatPlayCount(playCount)} plays',
//       trailingStyle: TextStyle(
//         color: theme.colorScheme.onSurfaceVariant,
//         fontWeight: FontWeight.w500,
//       ),
//     );
//   }

//   Widget _placeholder(ThemeData theme) => Container(
//         width: 48,
//         height: 48,
//         color: theme.colorScheme.surfaceContainerHighest,
//         child: Icon(Icons.music_note, color: theme.colorScheme.onSurfaceVariant),
//       );
// }

/// One-row list tile for Artists tab: order number, artist name, percent change.
// class _ArtistListTile extends StatelessWidget {
//   const _ArtistListTile({
//     required this.rank,
//     required this.artistName,
//     required this.percentChange,
//     this.onTap,
//   });

//   final int rank;
//   final String artistName;
//   final String percentChange;
//   final VoidCallback? onTap;

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final tile = _CommunityListTile(
//       rank: rank,
//       leading: CircleAvatar(
//         radius: 24,
//         backgroundColor: theme.colorScheme.primaryContainer,
//         child: Text(
//           artistName.isNotEmpty ? artistName[0].toUpperCase() : '?',
//           style: theme.textTheme.titleMedium?.copyWith(
//             color: theme.colorScheme.onPrimaryContainer,
//           ),
//         ),
//       ),
//       content: Text(
//         artistName,
//         style: theme.textTheme.bodyLarge,
//         overflow: TextOverflow.ellipsis,
//       ),
//       percentChange: percentChange,
//     );
//     if (onTap == null) return tile;
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(8),
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 4),
//         child: tile,
//       ),
//     );
//   }
// }

// class _WorksTab extends StatelessWidget {
//   const _WorksTab({required this.bundle});

//   final FakeDataBundle bundle;
//   static final _chartsRepository = ChartsRepository();

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Column(
//         children: [
//           Align(
//             alignment: AlignmentDirectional.centerEnd,
//             child: SizedBox(
//               width: 220,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Expanded(
//                     child: Dropdown(
//                       items: const ['Any Genre', 'Pop', 'Hip-Hop', 'Rock', 'Electronic'],
//                       onChanged: (value) {},
//                       value: 'Any Genre',
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Dropdown(
//                     items: const ['daily', 'weekly', 'monthly', 'quarterly'],
//                     onChanged: (value) {},
//                     value: 'weekly',
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           Expanded(
//             child: FutureBuilder(
//               future: _chartsRepository.getTopTracks(limit: 50),
//               builder: (context, snapshot) {
//                 final entries = snapshot.data ?? [];
//                 if (entries.isEmpty && snapshot.connectionState != ConnectionState.waiting) {
//                   final works = bundle.fakeWorks;
//                   return ListView.separated(
//                     itemCount: works.length,
//                     separatorBuilder: (context, i) => const Divider(height: 16),
//                     itemBuilder: (context, index) {
//                       final work = works[index];
//                       return _TrackListTile(
//                         rank: index + 1,
//                         artworkUrl: work['artworkUrl']!,
//                         trackName: work['trackName']!,
//                         artistName: work['artistName']!,
//                         percentChange: work['percentChange']!,
//                       );
//                     },
//                   );
//                 }
//                 if (entries.isEmpty) {
//                   return const Center(child: CircularProgressIndicator());
//                 }
//                 return ListView.separated(
//                   itemCount: entries.length,
//                   separatorBuilder: (context, i) => const Divider(height: 16),
//                   itemBuilder: (context, index) {
//                     final e = entries[index];
//                     return Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 8),
//                       child: _ChartTrackListTile(
//                         rank: e.rank,
//                         artworkUrl: e.artworkUrl,
//                         trackName: e.trackName,
//                         artistName: e.artistName,
//                         playCount: e.playCount,
//                       ),
//                     );
//                   },
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _ArtistsTab extends StatelessWidget {
//   const _ArtistsTab({required this.bundle});

//   final FakeDataBundle bundle;

//   @override
//   Widget build(BuildContext context) {
//     final artists = bundle.fakeArtists;
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Column(
//         children: [
//           Align(
//             alignment: AlignmentDirectional.centerEnd,
//             child: SizedBox(
//               width: 220,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Expanded(
//                     child: Dropdown(
//                       items: const ['Any Genre', 'Pop', 'Hip-Hop', 'Rock', 'Electronic'],
//                       onChanged: (value) {},
//                       value: 'Any Genre',
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Dropdown(
//                     items: const ['daily', 'weekly', 'monthly', 'quarterly'],
//                     onChanged: (value) {},
//                     value: 'daily',
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           Expanded(
//             child: ListView.separated(
//               itemCount: artists.length,
//               separatorBuilder: (context, i) => const Divider(height: 16),
//               itemBuilder: (context, index) {
//                 final artist = artists[index];
//                 final artistName = artist['artistName']!;
//                 return Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 8),
//                   child: _ArtistListTile(
//                     rank: index + 1,
//                     artistName: artistName,
//                     percentChange: artist['percentChange']!,
//                     onTap: () {
//                       showModalBottomSheet<void>(
//                         context: context,
//                         isScrollControlled: true,
//                         builder: (context) => DraggableScrollableSheet(
//                           initialChildSize: 1,
//                           minChildSize: 0.5,
//                           maxChildSize: 1,
//                           expand: false,
//                           builder: (context, scrollController) => UserProfileBottomSheetView(
//                             user: AppUser(
//                               id: 'artist-$index',
//                               username: artistName,
//                               isArtist: true,
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

class _TastemakersTab extends StatefulWidget {
  const _TastemakersTab({required this.bundle});

  final FakeDataBundle bundle;

  @override
  State<_TastemakersTab> createState() => _TastemakersTabState();
}

class _TastemakersTabState extends State<_TastemakersTab> {
  static const _pageSize = 10;

  List<String> get _filters =>
      SupabaseAuthProvider.isNonAnonymousUser ? ['Connections'] : [];

  final _followRepository = FollowRepository();
  final _cachedUsers = <AppUser>[];
  /// Per-user average tastemaker score and avg portfolio % change label.
  final _statsByUserId = <String, ({int score, String percent})>{};
  bool _isLoading = false;
  bool _hasMore = true;
  int _offset = 0;
  bool _connectionFilterSelected = false;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    _loadMore();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_hasMore || _isLoading) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  void _onFilterSelected(int index) {
    if (index == 0) {
      setState(() {
        _connectionFilterSelected = !_connectionFilterSelected;
        _cachedUsers.clear();
        _statsByUserId.clear();
        _offset = 0;
        _hasMore = true;
      });
      _loadMore();
    }
  }

  Future<void> _loadTastemakerStatsForCachedUsers() async {
    final need = _cachedUsers
        .where((u) => !_statsByUserId.containsKey(u.id))
        .toList();
    if (need.isEmpty) return;

    final repo = InvestmentRepository();
    final pop = PopularityRepository();
    final entries = await Future.wait(need.map((u) async {
      try {
        final list = await repo.getTrackInvestmentsByUserId(u.id);
        final computed = await computeTastemakerScoresForTracks(list, pop);
        final agg = aggregateTastemakerDisplayStats(computed);
        return MapEntry(
          u.id,
          (score: agg.avgScore, percent: agg.percentLabel),
        );
      } catch (_) {
        return MapEntry(
          u.id,
          (score: defaultTastemakerScore, percent: '—'),
        );
      }
    }));

    if (!mounted) return;
    setState(() {
      for (final e in entries) {
        _statsByUserId[e.key] = e.value;
      }
    });
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);
    try {
      final users = _connectionFilterSelected
          ? await _followRepository.getMutualConnections(
              limit: _pageSize,
              offset: _offset,
            )
          : await _followRepository.getUsers(
              limit: _pageSize,
              offset: _offset,
            );
      if (!mounted) return;
      setState(() {
        _cachedUsers.addAll(users);
        _offset += users.length;
        _hasMore = users.length >= _pageSize;
        _isLoading = false;
      });
      await _loadTastemakerStatsForCachedUsers();
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          if (_filters.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  for (var i = 0; i < _filters.length; i++)
                    FilterChip(
                      label: Text(_filters[i]),
                      labelPadding: EdgeInsets.zero,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      selected: i == 0 ? _connectionFilterSelected : false,
                      onSelected: (_) => _onFilterSelected(i),
                    ),
                ],
              ),
            ),
          Expanded(
            child: _cachedUsers.isEmpty && !_isLoading
                ? Center(
                    child: Text(
                      _connectionFilterSelected
                          ? 'No connections yet'
                          : 'No users',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  )
                : _cachedUsers.isEmpty && _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.separated(
                    controller: _scrollController,
                    itemCount: _cachedUsers.length + (_isLoading ? 1 : 0),
                    separatorBuilder: (context, _) => const Divider(height: 16),
                    itemBuilder: (context, index) {
                      if (index >= _cachedUsers.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final user = _cachedUsers[index];
                      final name = user.username ?? 'User';
                      final stat = _statsByUserId[user.id];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                        child: _TastemakerListTile(
                          rank: index + 1,
                          avatarUrl: user.avatarUrl,
                          name: name,
                          percentChange: stat?.percent ?? '—',
                          score: stat?.score ?? defaultTastemakerScore,
                          onTap: () {
                            showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              builder: (context) => DraggableScrollableSheet(
                                initialChildSize: 1,
                                minChildSize: 0.5,
                                maxChildSize: 1,
                                expand: false,
                                builder: (context, scrollController) =>
                                    UserProfileBottomSheetView(
                                  user: user,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
