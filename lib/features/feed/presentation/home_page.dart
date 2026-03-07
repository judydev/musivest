import 'package:flutter/material.dart';
import 'package:musivest/core/widgets/search_button.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';
import 'package:musivest/features/feed/presentation/feed_card.dart';
import 'package:musivest/features/investment/data/fakedata.dart';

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
                  ...fakeUsers.take(8).map(
                    (u) => Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _ProfileChip(
                        label: u['name']!,
                        avatarUrl: u['avatarUrl'],
                        isYou: false,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          FutureBuilder(
            future: loadDraculaTrackInvestments(),
            builder: (context, snapshot) {
              final item = snapshot.data;
              if (item != null) {
                return FeedCard(trackInvestments: item);
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: LinearProgressIndicator(),
                );
              }
              return FeedCard(trackInvestments: fakeTrackInvestmentsList[0]);
            },
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: fakeTrackInvestmentsList.length,
              itemBuilder: (context, index) {
                final item = fakeTrackInvestmentsList[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: FeedCard(trackInvestments: item),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileChip extends StatelessWidget {
  const _ProfileChip({
    required this.label,
    this.avatarUrl,
    this.isYou = false,
  });

  final String label;
  final String? avatarUrl;
  final bool isYou;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isYou)
          const ProfileAvatar(size: AvatarSize.small)
        else
          CircleAvatar(
            radius: 28,
            backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl!) : null,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: avatarUrl == null
                ? Icon(Icons.person, color: theme.colorScheme.onPrimaryContainer)
                : null,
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
  }
}