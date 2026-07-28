import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/weather_data.dart';
import 'glass_card.dart';

/// Weekly Temperature High & Low range comparison chart.
class WeeklyChartWidget extends StatelessWidget {
  final List<DailyForecast> dailyForecast;

  const WeeklyChartWidget({
    super.key,
    required this.dailyForecast,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    if (dailyForecast.isEmpty) return const SizedBox.shrink();

    // Determine global max and min across 7 days for range bar scaling
    final allMax = dailyForecast.map((d) => d.tempMax).reduce((a, b) => a > b ? a : b);
    final allMin = dailyForecast.map((d) => d.tempMin).reduce((a, b) => a < b ? a : b);
    final globalRange = (allMax - allMin).abs() < 1.0 ? 1.0 : allMax - allMin;

    return GlassCard(
      height: 280,
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.bar_chart_rounded, color: Colors.blueAccent, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'GRAFIK RENTANG SUHU MINGGUAN',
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
                'Min - Maks',
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.5),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: dailyForecast.take(7).map((day) {
                final dayName = DateFormat('EEE', 'id').format(day.date);
                final minPct = ((day.tempMin - allMin) / globalRange).clamp(0.0, 1.0);
                final maxPct = ((day.tempMax - allMin) / globalRange).clamp(0.0, 1.0);

                return Row(
                  children: [
                    SizedBox(
                      width: 44,
                      child: Text(
                        dayName,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      '${day.tempMin.round()}°',
                      style: TextStyle(
                        color: textColor.withValues(alpha: 0.6),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: textColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: (maxPct - minPct).clamp(0.1, 1.0),
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Colors.cyanAccent, Colors.orangeAccent],
                                ),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${day.tempMax.round()}°',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
