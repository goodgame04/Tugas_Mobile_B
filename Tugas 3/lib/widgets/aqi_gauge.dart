import 'dart:math';

import 'package:flutter/material.dart';

import '../models/air_quality_models.dart';

class AqiGauge extends StatelessWidget {
  const AqiGauge({
    super.key,
    required this.aqi,
    required this.level,
    this.size = 190,
  });

  final int aqi;
  final AqiLevel level;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final normalized = (aqi / 300.0).clamp(0.03, 1.0);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: normalized),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, animatedProgress, child) {
        return SizedBox(
          width: size,
          height: size * 0.84,
          child: CustomPaint(
            painter: _AqiArcPainter(
              progress: animatedProgress,
              activeColor: level.color,
              trackColor: theme.colorScheme.onSurface.withValues(alpha: 0.10),
            ),
            child: child,
          ),
        );
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 12),
          Text(
            'INDEKS AQI',
            style: theme.textTheme.labelSmall?.copyWith(
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$aqi',
            style: theme.textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.05,
              color: level.color,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: level.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: level.color.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(level.icon, size: 15, color: level.color),
                const SizedBox(width: 6),
                Text(
                  level.label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: level.color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AqiArcPainter extends CustomPainter {
  _AqiArcPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const startAngle = 140 * pi / 180;
    const sweepTotal = 260 * pi / 180;
    const strokeWidth = 14.0;

    final center = Offset(size.width / 2, size.height * 0.54);
    final radius = min(size.width, size.height) / 2 - strokeWidth;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawArc(rect, startAngle, sweepTotal, false, trackPaint);

    final sweepActive = sweepTotal * progress;
    final activePaint = Paint()
      ..shader = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepTotal,
        colors: [
          activeColor.withValues(alpha: 0.65),
          activeColor,
        ],
        transform: const GradientRotation(0),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawArc(rect, startAngle, sweepActive, false, activePaint);

    // Indikator titik ujung kurva
    final knobAngle = startAngle + sweepActive;
    final knobCenter = Offset(
      center.dx + radius * cos(knobAngle),
      center.dy + radius * sin(knobAngle),
    );

    final glowPaint = Paint()
      ..color = activeColor.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(knobCenter, 10, glowPaint);

    final knobPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(knobCenter, 5, knobPaint);
  }

  @override
  bool shouldRepaint(covariant _AqiArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
