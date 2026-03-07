import 'package:flutter/material.dart';
import 'package:musivest/core/theme.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';
import 'package:musivest/features/investment/presentation/score_badge.dart';

/// UI-only row: artwork on the left; work name, artist, and investment summary on the right.
class InvestmentCard extends StatelessWidget {
  const InvestmentCard({
    super.key,
    required this.trackInvestments,
  });

  final TrackInvestments trackInvestments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                  trackInvestments.track.trackName,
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
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Text(
                          r'$1.1k',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: fontSize36,
                          ),
                        ),
                        Positioned(
                          top: -10,
                          right: -20,
                          child: Text(
                            '+75.06%',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: const Color(0xFF0D9488),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    ScoreBadge(score: '2.7', badgeSize: ScoreBadgeSize.medium),
                  ],
                  ),
                ),
              ],
            ),
          ),
        ],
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
