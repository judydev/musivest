import 'package:flutter/material.dart';

/// A single point for the line chart: date (x) and investment amount (y).
class ChartPoint {
  const ChartPoint({required this.date, required this.amount});

  final DateTime date;
  final double amount;
}

/// UI-only line chart. X-axis = date, Y-axis = investment amount.
class LineChart extends StatelessWidget {
  const LineChart({
    super.key,
    required this.points,
    this.height = 200,
  });

  final List<ChartPoint> points;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            'No data',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: CustomPaint(
        painter: _LineChartPainter(
          points: points,
          textStyle: Theme.of(context).textTheme.labelSmall!,
          color: Theme.of(context).colorScheme.primary,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.points,
    required this.textStyle,
    required this.color,
  });

  final List<ChartPoint> points;
  final TextStyle textStyle;
  final Color color;

  static const _paddingLeft = 48.0;
  static const _paddingRight = 16.0;
  static const _paddingTop = 8.0;
  static const _paddingBottom = 24.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final chartWidth = size.width - _paddingLeft - _paddingRight;
    final chartHeight = size.height - _paddingTop - _paddingBottom;
    if (chartWidth <= 0 || chartHeight <= 0) return;

    final dates = points.map((p) => p.date).toList();
    final amounts = points.map((p) => p.amount).toList();
    final minX = dates.first.millisecondsSinceEpoch.toDouble();
    final maxX = dates.last.millisecondsSinceEpoch.toDouble();
    final minY = amounts.reduce((a, b) => a < b ? a : b);
    final maxY = amounts.reduce((a, b) => a > b ? a : b);
    final rangeX = maxX - minX;
    final rangeY = (maxY - minY).clamp(1.0, double.infinity);

    double xToChart(DateTime d) {
      final t = (d.millisecondsSinceEpoch.toDouble() - minX) / rangeX;
      return _paddingLeft + t * chartWidth;
    }

    double yToChart(double amount) {
      final t = (amount - minY) / rangeY;
      return _paddingTop + chartHeight - t * chartHeight;
    }

    // Line path
    final path = Path();
    path.moveTo(xToChart(dates[0]), yToChart(amounts[0]));
    for (var i = 1; i < points.length; i++) {
      path.lineTo(xToChart(dates[i]), yToChart(amounts[i]));
    }

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawPath(path, linePaint);

    // Highlight each point with a circle
    const pointRadius = 5.0;
    final pointFillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final pointStrokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    for (var i = 0; i < points.length; i++) {
      final cx = xToChart(dates[i]);
      final cy = yToChart(amounts[i]);
      canvas.drawCircle(Offset(cx, cy), pointRadius, pointFillPaint);
      canvas.drawCircle(Offset(cx, cy), pointRadius, pointStrokePaint);
    }

    // Y-axis labels (min and max amount)
    final yLabelPaint = TextPainter(
      text: TextSpan(text: _formatAmount(minY), style: textStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    yLabelPaint.paint(
      canvas,
      Offset(0, _paddingTop + chartHeight - yLabelPaint.height),
    );

    final yLabelMaxPaint = TextPainter(
      text: TextSpan(text: _formatAmount(maxY), style: textStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    yLabelMaxPaint.paint(canvas, Offset(0, _paddingTop));

    // X-axis labels (first and last date)
    final xLabelFirst = TextPainter(
      text: TextSpan(text: _formatDate(dates.first), style: textStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    xLabelFirst.paint(
      canvas,
      Offset(_paddingLeft, size.height - _paddingBottom),
    );

    final xLabelLast = TextPainter(
      text: TextSpan(text: _formatDate(dates.last), style: textStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    xLabelLast.paint(
      canvas,
      Offset(size.width - _paddingRight - xLabelLast.width, size.height - _paddingBottom),
    );
  }

  String _formatDate(DateTime d) => '${d.month}/${d.day}';

  String _formatAmount(double value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
    return value.toStringAsFixed(0);
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.color != color ||
        oldDelegate.textStyle != textStyle;
  }
}
