import 'package:flutter/material.dart';
import '../../account/presentation/profile_avatar.dart';
import 'score_badge.dart';

class ProfileScore extends StatelessWidget {
  const ProfileScore({super.key, required this.score});

  final String score;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const ProfileAvatar(size: AvatarSize.large),
          Positioned(
            top: -4,
            right: -4,
            child: ScoreBadge(score: score),
          ),
        ],
      ),
    );
  }
}