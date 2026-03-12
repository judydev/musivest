import 'package:flutter/material.dart';
import 'package:musivest/core/theme.dart';

class WalletValue extends StatelessWidget {
  const WalletValue({
    super.key,
    required this.amount,
    required this.percentChange,
  });

  final String amount;
  final String percentChange;


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.centerLeft,
        children: [
          Text(
            amount,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: fontSize80,
              color: themeBlack,
            ),
          ),
          Positioned(
            right: -20,
            top: -12,
            child: Text(
              percentChange,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: themeTeal,
                fontWeight: FontWeight.bold,
                fontSize: fontSize20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}