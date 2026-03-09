import 'package:flutter/material.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';
import 'package:musivest/features/account/presentation/user_profile_bottom_sheet_view.dart';
import 'package:musivest/features/auth/domain/entities/app_user.dart';
import 'package:musivest/features/community/data/repositories/follow_repository.dart';
import 'package:musivest/features/feed/presentation/feed_card.dart';
import 'package:musivest/features/investment/data/fakedata.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<(FakeDataBundle, List<AppUser>)> _loadHomeData() async {
    final results = await Future.wait([
      loadFakeDataBundle(),
      FollowRepository().getMutualConnections(),
    ]);
    return (results[0] as FakeDataBundle, results[1] as List<AppUser>);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(FakeDataBundle, List<AppUser>)>(
      future: _loadHomeData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: LinearProgressIndicator()),
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return Scaffold(
            body: Center(
              child: Text('Failed to load data: ${snapshot.error}'),
            ),
          );
        }
        final bundle = data.$1;
        final mutualConnections = data.$2;
        final items = bundle.trackInvestmentsList;
        return Scaffold(
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: SizedBox(
                    height: 88,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        const ProfileAvatar(size: AvatarSize.medium),
                        const SizedBox(width: 12),
                        ...List.generate(
                          mutualConnections.length,
                          (index) {
                            final user = mutualConnections[index];
                            final label = user.username ?? 'User';
                            return Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: _ProfileChip(
                                label: label,
                                avatarUrl: user.avatarUrl,
                                isYou: false,
                                onTap: () {
                                  showModalBottomSheet<void>(
                                    context: context,
                                    isScrollControlled: true,
                                    builder: (context) =>
                                        DraggableScrollableSheet(
                                      initialChildSize: 1,
                                      minChildSize: 0.5,
                                      maxChildSize: 1,
                                      expand: false,
                                      builder: (context, scrollController) =>
                                          UserProfileBottomSheetView(
                                        user: user,
                                        bundle: bundle,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: FeedCard(trackInvestments: items[index]),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// class _TrendingSection extends StatelessWidget {
//   const _TrendingSection({required this.repository});

//   final ChartsRepository repository;

//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder(
//       future: repository.getTopTracks(limit: 10),
//       builder: (context, snapshot) {
//         final entries = snapshot.data ?? [];
//         if (entries.isEmpty) return const SizedBox.shrink();

//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Padding(
//               padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
//               child: Text(
//                 'Trending',
//                 style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                       fontWeight: FontWeight.w600,
//                     ),
//               ),
//             ),
//             SizedBox(
//               height: 300,
//               child: ListView.builder(
//                 scrollDirection: Axis.horizontal,
//                 padding: const EdgeInsets.symmetric(horizontal: 12),
//                 itemCount: entries.length,
//                 itemBuilder: (context, index) {
//                   final ti = chartEntryToTrackInvestments(entries[index]);
//                   return Padding(
//                     padding: const EdgeInsets.only(right: 12),
//                     child: SizedBox(
//                       width: 300,
//                       child: FeedCard(trackInvestments: ti),
//                     ),
//                   );
//                 },
//               ),
//             ),
//             const SizedBox(height: 8),
//           ],
//         );
//       },
//     );
//   }
// }

class _ProfileChip extends StatelessWidget {
  const _ProfileChip({
    required this.label,
    this.avatarUrl,
    this.isYou = false,
    this.onTap,
  });

  final String label;
  final String? avatarUrl;
  final bool isYou;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ProfileAvatar(
          size: AvatarSize.small,
          imageUrl: isYou ? null : avatarUrl,
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 64,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: content,
      ),
    );
  }
}