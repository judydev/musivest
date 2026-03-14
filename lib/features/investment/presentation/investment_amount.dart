import 'package:flutter/material.dart';
import 'package:musivest/core/theme.dart';

String _formatAmount(double amount) {
  return '\$${amount.toStringAsFixed(2)}';
}

String _formatPercentChange(double percentChange) {
  return '${percentChange.toStringAsFixed(2)}%';
}

class PercentageGrowth extends StatelessWidget {
  const PercentageGrowth({
    super.key,
    required this.percentChange,
    this.fontSize = 12,
  });

  final double percentChange;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      _formatPercentChange(percentChange),
      style: theme.textTheme.labelMedium?.copyWith(
        color: percentChange >= 0 ? Colors.green : Colors.red,
        fontWeight: FontWeight.bold,
        fontSize: fontSize,
      ),
    );
  }
}

class InvestmentAmount extends StatelessWidget {
  final double amount;
  final double percentChange;

  const InvestmentAmount({
    super.key,
    required this.amount,
    required this.percentChange,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Text(
          _formatAmount(amount),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: fontSize36,
          ),
        ),
        Positioned(
          top: -10,
          right: -20,
          child: PercentageGrowth(percentChange: percentChange, fontSize: 12),
        ),
      ],
    );
  }
}