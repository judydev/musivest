import 'package:flutter/material.dart';
import 'package:musivest/core/theme.dart';

class InvestmentSummary extends StatelessWidget {
  final String amount;
  final String percentChange;

  const InvestmentSummary({
    super.key,
    this.amount = r'$1.1k',
    this.percentChange = '+75.06%',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Text(
          amount,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: fontSize36,
          ),
        ),
        Positioned(
          top: -10,
          right: -20,
          child: Text(
            percentChange,
            style: theme.textTheme.labelMedium?.copyWith(
              color: const Color(0xFF0D9488),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}