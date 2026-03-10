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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          amount,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: fontSize64,
            color: const Color.fromARGB(190, 0, 0, 0),
          ),
        ),
        Transform.translate(
          offset: const Offset(-80, -12),
          child: Text(
            percentChange,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: teal,
              fontWeight: FontWeight.bold,
              fontSize: fontSize20,
            ),
          ),
        ),
      ],
    );
  }
}