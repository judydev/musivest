import 'package:flutter/material.dart';
import 'package:musivest/core/theme.dart';

class RankBadge extends StatelessWidget {
  final int rank;
  const RankBadge({super.key, required this.rank});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CircleAvatar(
      radius: 48,
      backgroundColor: Colors.grey[500],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Rank',
            style: theme.textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.bold,
              fontSize: fontSize12,
            ),
          ),
          Text(
            '#$rank',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: fontSize36,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}