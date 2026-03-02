import 'package:flutter/material.dart';

/// UI-only badge showing an investment score (e.g. numeric or label).
class InvestmentScore extends StatelessWidget {
  const InvestmentScore({
    super.key,
    this.score,
  });

  /// Score to show; if null, shows a placeholder.
  final String? score;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = score ?? '—';

    return Badge(
      label: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: theme.colorScheme.primaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Icon(
        Icons.trending_up,
        size: 20,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}