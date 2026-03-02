import 'package:flutter/material.dart';
import '../../account/presentation/profile_picture.dart';
import 'investment_score.dart';

/// Profile picture with investment score badge overlaid at top-right.
class ProfileScore extends StatelessWidget {
  const ProfileScore({super.key, this.score = '100'});

  final String score;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const ProfilePicture(),
          Positioned(
            top: -4,
            right: -4,
            child: InvestmentScore(score: score),
          ),
        ],
      ),
    );
  }
}