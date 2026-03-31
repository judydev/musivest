import 'package:flutter/material.dart';

/// A single point for the line chart: date (x) and investment amount (y).
class ChartPoint {
  const ChartPoint({required this.date, required this.amount});

  final DateTime date;
  final double amount;
}

DateTime _monthStart(DateTime d) => DateTime(d.year, d.month);

List<ChartPoint> _recentThreeMonthPoints(List<ChartPoint> points) {
  if (points.isEmpty) return [];
  final now = DateTime.now();
  final startMonth = DateTime(now.year, now.month - 2);
  final endExclusive = DateTime(now.year, now.month + 1);
  final result = points
      .where((p) =>
          !_monthStart(p.date).isBefore(startMonth) &&
          _monthStart(p.date).isBefore(endExclusive))
      .toList()
    ..sort((a, b) => a.date.compareTo(b.date));
  return result;
}

/// UI-only line chart. X-axis = date, Y-axis = investment amount.
class _LineChart extends StatelessWidget {
  const _LineChart({
    required this.points,
    this.height = 200,
    this.title,
  });

  final List<ChartPoint> points;
  final double height;
  final String? title;

  static const _monthNames = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static String _defaultDateFormatter(DateTime d) => _monthNames[d.month - 1];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const titleAreaHeight = 40.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final hasTitle = title != null && title!.isNotEmpty;
        final maxHeight = constraints.maxHeight;
        final chartHeight = maxHeight.isFinite && hasTitle
            ? (maxHeight - titleAreaHeight).clamp(0.0, height)
            : height;
        final windowedPoints = _recentThreeMonthPoints(points);

        final chartContent = windowedPoints.isEmpty
            ? SizedBox(
                height: chartHeight,
                child: Center(
                  child: Text(
                    'No popularity data',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            : SizedBox(
                height: chartHeight,
                child: CustomPaint(
                  painter: _LineChartPainter(
                    points: windowedPoints,
                    textStyle: theme.textTheme.labelSmall!,
                    color: theme.colorScheme.primary,
                    gridColor: theme.colorScheme.outline.withAlpha(64),
                    dateFormatter: _defaultDateFormatter,
                  ),
                  size: Size.infinite,
                ),
              );

        if (hasTitle) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              chartContent,
            ],
          );
        }
        return chartContent;
      },
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.points,
    required this.textStyle,
    required this.color,
    required this.gridColor,
    required this.dateFormatter,
  });

  final List<ChartPoint> points;
  final TextStyle textStyle;
  final Color color;
  final Color gridColor;
  final String Function(DateTime) dateFormatter;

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
    final rawMinY = amounts.reduce((a, b) => a < b ? a : b);
    final rawMaxY = amounts.reduce((a, b) => a > b ? a : b);
    // Keep zero visible on the Y-axis so positive/negative change is legible.
    final minY = rawMinY > 0 ? 0.0 : rawMinY;
    final maxY = rawMaxY < 0 ? 0.0 : rawMaxY;
    final rangeX = (maxX - minX).clamp(1.0, double.infinity);
    final rangeY = (maxY - minY).clamp(1.0, double.infinity);
    final singleX = dates.length == 1;

    double xToChart(DateTime d) {
      if (singleX) return _paddingLeft + (chartWidth / 2);
      final t = (d.millisecondsSinceEpoch.toDouble() - minX) / rangeX;
      return _paddingLeft + t * chartWidth;
    }

    double yToChart(double amount) {
      final t = (amount - minY) / rangeY;
      return _paddingTop + chartHeight - t * chartHeight;
    }

    // Horizontal grid lines
    const gridLineCount = 4;
    final gridPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 1; i < gridLineCount; i++) {
      final t = i / gridLineCount;
      final yVal = minY + t * rangeY;
      final y = yToChart(yVal);
      canvas.drawLine(
        Offset(_paddingLeft, y),
        Offset(_paddingLeft + chartWidth, y),
        gridPaint,
      );
    }
    if (minY < 0 && maxY > 0) {
      final zeroY = yToChart(0);
      canvas.drawLine(
        Offset(_paddingLeft, zeroY),
        Offset(_paddingLeft + chartWidth, zeroY),
        gridPaint,
      );
      final zeroLabel = TextPainter(
        text: TextSpan(text: _formatAmount(0), style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      zeroLabel.paint(
        canvas,
        Offset(0, zeroY - (zeroLabel.height / 2)),
      );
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
      text: TextSpan(text: dateFormatter(dates.first), style: textStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    xLabelFirst.paint(
      canvas,
      Offset(_paddingLeft, size.height - _paddingBottom),
    );

    final xLabelLast = TextPainter(
      text: TextSpan(text: dateFormatter(dates.last), style: textStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    xLabelLast.paint(
      canvas,
      Offset(size.width - _paddingRight - xLabelLast.width, size.height - _paddingBottom),
    );
  }

  String _formatAmount(double value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
    return value.toStringAsFixed(0);
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.color != color ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.textStyle != textStyle;
  }
}

class TrackMonthlyPopularityPercentageChangeLineChart extends StatelessWidget {
  const TrackMonthlyPopularityPercentageChangeLineChart({
    super.key,
    required this.points,
    this.height = 200,
  });
  
  final List<ChartPoint> points;
  final double height;

  @override
  Widget build(BuildContext context) {
    return _LineChart(
      points: points,
      height: height,
      title: 'Monthly Popularity Percentage Change',
    );
  }
}