import 'dart:math';

import 'package:flutter/material.dart';

import '../models/air_quality_models.dart';

class HourlyTrendChart extends StatefulWidget {
  const HourlyTrendChart({
    super.key,
    required this.points,
    required this.accentColor,
  });

  final List<HourlyAqiPoint> points;
  final Color accentColor;

  @override
  State<HourlyTrendChart> createState() => _HourlyTrendChartState();
}

class _HourlyTrendChartState extends State<HourlyTrendChart> {
  int? _selectedIndex;

  @override
  void didUpdateWidget(covariant HourlyTrendChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedIndex != null && _selectedIndex! >= widget.points.length) {
      _selectedIndex = null;
    }
  }

  void _selectByPosition(Offset localPosition, double width) {
    if (widget.points.isEmpty) return;
    const horizontalPadding = 16.0;
    final usableWidth = max(1.0, width - horizontalPadding * 2);
    final relative = ((localPosition.dx - horizontalPadding) / usableWidth).clamp(0.0, 1.0);
    final index = (relative * (widget.points.length - 1)).round();
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final points = widget.points;
    if (points.isEmpty) return const SizedBox.shrink();

    final selectedIdx = _selectedIndex ?? (points.length - 1);
    final selectedPoint = points[selectedIdx];
    final selectedLevel = aqiLevelFromValue(selectedPoint.aqi);

    final values = points.map((e) => e.aqi).toList();
    final minVal = values.reduce(min);
    final maxVal = values.reduce(max);
    final avgVal = (values.reduce((a, b) => a + b) / values.length).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tren AQI 24 Jam',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ketuk grafik untuk melihat nilai tiap jam',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: selectedLevel.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${selectedPoint.hourLabel == 'Skrg' ? 'Saat ini' : '${selectedPoint.hourLabel}:00'} • AQI ${selectedPoint.aqi}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: selectedLevel.color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) =>
                      _selectByPosition(details.localPosition, constraints.maxWidth),
                  onHorizontalDragUpdate: (details) =>
                      _selectByPosition(details.localPosition, constraints.maxWidth),
                  child: SizedBox(
                    height: 150,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _TrendChartPainter(
                        points: points,
                        selectedIndex: selectedIdx,
                        lineColor: widget.accentColor,
                        gridColor: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                        labelColor: theme.colorScheme.onSurface.withValues(alpha: 0.58),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _MiniStat(label: 'Minimum', value: '$minVal'),
                _MiniStat(label: 'Rata-rata', value: '$avgVal'),
                _MiniStat(label: 'Puncak', value: '$maxVal'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendChartPainter extends CustomPainter {
  _TrendChartPainter({
    required this.points,
    required this.selectedIndex,
    required this.lineColor,
    required this.gridColor,
    required this.labelColor,
  });

  final List<HourlyAqiPoint> points;
  final int selectedIndex;
  final Color lineColor;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 16.0;
    const rightPad = 16.0;
    const topPad = 16.0;
    const bottomPad = 28.0;

    final chartWidth = size.width - leftPad - rightPad;
    final chartHeight = size.height - topPad - bottomPad;

    final values = points.map((e) => e.aqi.toDouble()).toList();
    final minVal = max(0.0, values.reduce(min) - 12);
    final maxVal = max(minVal + 20, values.reduce(max) + 12);

    // Garis kisi horizontal
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (int i = 0; i <= 3; i++) {
      final y = topPad + (chartHeight / 3) * i;
      canvas.drawLine(Offset(leftPad, y), Offset(size.width - rightPad, y), gridPaint);
    }

    final coords = <Offset>[];
    for (int i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? leftPad + chartWidth / 2
          : leftPad + (chartWidth * i / (points.length - 1));
      final normY = (points[i].aqi - minVal) / (maxVal - minVal);
      final y = topPad + chartHeight * (1 - normY);
      coords.add(Offset(x, y));
    }

    // Kurva halus
    final linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (int i = 0; i < coords.length - 1; i++) {
      final p0 = coords[i];
      final p1 = coords[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(coords.last.dx, topPad + chartHeight)
      ..lineTo(coords.first.dx, topPad + chartHeight)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.28),
          lineColor.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(leftPad, topPad, chartWidth, chartHeight));
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, strokePaint);

    // Garis vertikal indikator pilihan
    final selectedCoord = coords[selectedIndex];
    final guidePaint = Paint()
      ..color = lineColor.withValues(alpha: 0.35)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(selectedCoord.dx, topPad),
      Offset(selectedCoord.dx, topPad + chartHeight),
      guidePaint,
    );

    // Titik data & label sumbu X
    for (int i = 0; i < coords.length; i++) {
      final isSelected = i == selectedIndex;
      if (isSelected) {
        canvas.drawCircle(
          coords[i],
          7,
          Paint()..color = lineColor.withValues(alpha: 0.25),
        );
        canvas.drawCircle(coords[i], 4.5, Paint()..color = lineColor);
        canvas.drawCircle(coords[i], 2.2, Paint()..color = Colors.white);
      } else {
        canvas.drawCircle(
          coords[i],
          2.6,
          Paint()..color = lineColor.withValues(alpha: 0.6),
        );
      }

      final textPainter = TextPainter(
        text: TextSpan(
          text: points[i].hourLabel,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? lineColor : labelColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(coords[i].dx - textPainter.width / 2, topPad + chartHeight + 8),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TrendChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.lineColor != lineColor;
  }
}
