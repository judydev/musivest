import 'package:flutter/material.dart';
import 'package:musivest/core/widgets/search_button.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';
import 'package:musivest/features/account/presentation/user_profile_bottom_sheet_view.dart';
import 'package:musivest/features/auth/domain/entities/app_user.dart';
// import 'package:musivest/features/charts/data/repositories/charts_repository.dart';
// import 'package:musivest/features/feed/data/chart_entry_mapper.dart';
import 'package:musivest/features/feed/presentation/feed_card.dart';
import 'package:musivest/features/investment/data/fakedata.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';

// final _chartsRepository = ChartsRepository();

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          SearchButton(onSearch: () {}),
        ],
      ),
      body: Column(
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
                  ...List.generate(8, (index) {
                    final u = fakeUsers[index];
                    final name = u['name']!;
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _ProfileChip(
                        label: name,
                        avatarUrl: u['avatarUrl'],
                        isYou: false,
                        onTap: () {
                          showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            // useSafeArea: true,
                            builder: (context) => DraggableScrollableSheet(
                              initialChildSize: 1,
                              minChildSize: 0.5,
                              maxChildSize: 1,
                              expand: false,
                              builder: (context, scrollController) =>
                                  UserProfileBottomSheetView(
                                user: AppUser(id: 'user-$index', username: name),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          // _TrendingSection(repository: _chartsRepository),
          Expanded(
            child: FutureBuilder<TrackInvestments>(
              future: loadDraculaTrackInvestments(),
              builder: (context, snapshot) {
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: 1 + fakeTrackInvestmentsList.length,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      if (snapshot.hasData) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: FeedCard(trackInvestments: snapshot.data!),
                        );
                      }
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.only(bottom: 16),
                          child: LinearProgressIndicator(),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: FeedCard(trackInvestments: fakeTrackInvestmentsList[0]),
                      );
                    }
                    final item = fakeTrackInvestmentsList[index - 1];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: FeedCard(trackInvestments: item),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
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