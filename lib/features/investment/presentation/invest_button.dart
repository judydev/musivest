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
        final t = track;
        final artistImg = t != null && t.artistImageUrl.isNotEmpty
            ? t.artistImageUrl
            : (t != null && t.artworkUrl.isNotEmpty ? t.artworkUrl : null);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => InvestPage1(
              trackId: t?.id ?? '',
              artistId: t?.artistId ?? '',
              artistName: t?.artistName ?? '',
              trackName: t?.trackName ?? '',
              artistImageUrl: artistImg,
              artworkUrl: t != null && t.artworkUrl.isNotEmpty ? t.artworkUrl : null,
            ),
          ),
        );
      },
      child: const Text('Invest'),
    );
  }
}
