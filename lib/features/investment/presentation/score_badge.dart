import 'dart:math' as math;
import 'package:flutter/material.dart';

enum ScoreBadgeSize {
  small(30),
  medium(56),
  large(84);

  const ScoreBadgeSize(this.size);

  final double size;
}

/// UI-only starburst badge showing a numeric score.
class ScoreBadge extends StatelessWidget {
  const ScoreBadge({
    super.key,
    required this.score,
    this.badgeSize = ScoreBadgeSize.medium,
  });

  /// Score to show inside the badge.
  final int score;

  /// Preset badge size (small 30, medium 56, large 84). Score font size scales with it.
  final ScoreBadgeSize badgeSize;

  /// Font size scales with badge size (~36% of badge size).
  static double fontSizeForBadgeSize(double badgeSize) => badgeSize * 0.36;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = badgeSize.size;
    final textStyle = theme.textTheme.headlineSmall?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w800,
      fontSize: fontSizeForBadgeSize(s),
    );

    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(s, s),
            painter: _StarburstPainter(
              color: const Color(0xFF1D9BF0), // bright blue similar to reference
            ),
          ),
          Text(score.toString(), style: textStyle),
        ],
      ),
    );
  }
}

class _StarburstPainter extends CustomPainter {
  _StarburstPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;
    final innerRadius = outerRadius * 0.7;

    const spikes = 12;
    final path = Path();

    for (int i = 0; i < spikes * 2; i++) {
      final isOuter = i.isEven;
      final radius = isOuter ? outerRadius : innerRadius;
      final angle = (i * (3.141592653589793 / spikes));

      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _StarburstPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}