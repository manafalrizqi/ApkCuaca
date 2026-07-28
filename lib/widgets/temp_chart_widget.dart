import 'package:flutter/material.dart';
import '../models/weather_data.dart';
import 'glass_card.dart';

/// 24-Hour Temperature Curve Chart using CustomPainter.
class TempChartWidget extends StatelessWidget {
  final List<HourlyForecast> hourlyForecast;

  const TempChartWidget({
    super.key,
    required this.hourlyForecast,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    if (hourlyForecast.isEmpty) {
      return const SizedBox.shrink();
    }

    return GlassCard(
      height: 220,
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.show_chart_rounded, color: Colors.cyanAccent, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'GRAFIK SUHU 24 JAM',
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.6),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
              Text(
                'Trend 24 Jam',
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.5),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: CustomPaint(
              size: Size.infinite,
              painter: _TempChartPainter(
                forecast: hourlyForecast,
                textColor: textColor,
                lineColor: Colors.cyanAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TempChartPainter extends CustomPainter {
  final List<HourlyForecast> forecast;
  final Color textColor;
  final Color lineColor;

  _TempChartPainter({
    required this.forecast,
    required this.textColor,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (forecast.length < 2) return;

    final temps = forecast.map((f) => f.temperature).toList();
    final double minTemp = temps.reduce((a, b) => a < b ? a : b);
    final double maxTemp = temps.reduce((a, b) => a > b ? a : b);
    final double tempRange = (maxTemp - minTemp).abs() < 0.1 ? 1.0 : maxTemp - minTemp;

    final double stepX = size.width / (forecast.length - 1);
    const double paddingY = 24.0;
    final double availableHeight = size.height - (paddingY * 2);

    final List<Offset> points = [];
    for (int i = 0; i < forecast.length; i++) {
      final x = i * stepX;
      final normalizedY = (forecast[i].temperature - minTemp) / tempRange;
      final y = size.height - paddingY - (normalizedY * availableHeight);
      points.add(Offset(x, y));
    }

    // Draw background gradient area
    final Path path = Path();
    path.moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];
      final controlP1 = Offset(p1.dx + (p2.dx - p1.dx) / 2, p1.dy);
      final controlP2 = Offset(p1.dx + (p2.dx - p1.dx) / 2, p2.dy);
      path.cubicTo(controlP1.dx, controlP1.dy, controlP2.dx, controlP2.dy, p2.dx, p2.dy);
    }

    final Path fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.35),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    // Draw spline curve
    final Paint linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    // Draw min and max temp highlight dots and labels
    final TextPainter textPainter = TextPainter(textDirection: TextDirection.ltr);

    for (int i = 0; i < points.length; i += 4) {
      final p = points[i];
      final tempVal = forecast[i].temperature.round();

      // Dot
      final Paint dotPaint = Paint()..color = Colors.white;
      canvas.drawCircle(p, 4, dotPaint);

      // Temperature label
      textPainter.text = TextSpan(
        text: '$tempVal°',
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(p.dx - (textPainter.width / 2), p.dy - 16),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TempChartPainter oldDelegate) => true;
}
