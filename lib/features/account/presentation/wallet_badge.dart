import 'package:flutter/material.dart';
import 'package:musivest/core/theme.dart';

class WalletBadge extends StatelessWidget {
  const WalletBadge({
    super.key,
    required this.amount,
    required this.percentChange,
  });

  final String amount;
  final String? percentChange;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(40),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('wallet', style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: fontSize12,
                fontStyle: FontStyle.italic,
              ),),
              Text(
                amount,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: fontSize36,
                ),
              ),
            ],
          ),
        ),
        if (percentChange != null)
          Positioned(
            top: -20,
            right: -4,
            child: Text(
              percentChange!,
              style: theme.textTheme.labelMedium?.copyWith(
                color: const Color(0xFF0D9488),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
      ],
    );
  }
}
