import 'package:flutter/material.dart';
import 'package:musivest/core/theme.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';
import 'package:musivest/features/auth/domain/entities/app_user.dart';
import 'package:musivest/features/investment/presentation/score_badge.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.user,
    this.tastemakerScore = defaultTastemakerScore,
  });

  final AppUser user;
  final int tastemakerScore;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Profile avatar on the left
        const SizedBox(width: 16),
        Stack(
          clipBehavior: Clip.none,
          children: [
            ProfileAvatar(size: AvatarSize.medium, imageUrl: user.avatarUrl),
            Positioned(
              right: 0,
              child: ScoreBadge(
                score: tastemakerScore,
                badgeSize: ScoreBadgeSize.small,
              ),
            ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Artist name on top
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Text(
                  user.username ?? 'Anonymous',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 8),
              // Row: followers, investments; investors only for artists
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const _ProfileStat(value: '0', label: 'Followers'),
                  const SizedBox(width: 24),
                  const _ProfileStat(value: '0', label: 'Investments'),
                  if (user.isArtist) ...[
                    const SizedBox(width: 24),
                    const _ProfileStat(value: '0', label: 'Investors'),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
