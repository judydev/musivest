import 'package:flutter/material.dart';
import 'package:musivest/core/theme.dart';
import 'package:musivest/features/investment/domain/entities/track.dart';
import 'package:musivest/features/investment/presentation/invest_page1.dart';

class InvestButton extends StatelessWidget {
  const InvestButton({super.key, this.track});

  final Track? track;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: themeGreen,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(
          // fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        visualDensity: VisualDensity.compact,
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => InvestPage1(
              trackId: track?.id ?? '',
              artistId: track?.artistId ?? '',
              artistName: track?.artistName ?? '',
              trackName: track?.trackName ?? '',
              artistImageUrl: track?.artistImageUrl,
              artworkUrl: track?.artworkUrl,
            ),
          ),
        );
      },
      child: const Text('Invest'),
    );
  }
}
