import 'package:flutter/material.dart';
import 'package:musivest/core/constants.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';
import 'package:musivest/features/auth/domain/entities/app_user.dart';
import 'package:musivest/features/investment/presentation/score_badge.dart';

/// Stats shown in the profile header. Fetched from the database.
class ProfileStats {
  const ProfileStats({
    required this.followers,
    required this.investments,
    this.investors,
  });

  final int followers;
  final int investments;
  /// For artists only: count of unique users who invested in their tracks.
  final int? investors;
}

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.user,
    this.tastemakerScore = defaultTastemakerScore,
    this.stats,
  });

  final AppUser user;
  final int tastemakerScore;
  /// When null, displays 0 for all stats. Pass fetched [ProfileStats] for real values.
  final ProfileStats? stats;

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
                  _ProfileStat(value: stats?.followers ?? 0, label: 'Followers'),
                  const SizedBox(width: 24),
                  _ProfileStat(value: stats?.investments ?? 0, label: 'Investments'),
                  if (user.isArtist) ...[
                    const SizedBox(width: 24),
                    _ProfileStat(value: stats?.investors ?? 0, label: 'Investors'),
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

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          '$value',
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
