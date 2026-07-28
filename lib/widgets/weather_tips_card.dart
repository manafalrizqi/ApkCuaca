import 'package:flutter/material.dart';
import '../models/weather_data.dart';
import '../utils/weather_tips_helper.dart';
import 'glass_card.dart';

/// Glassmorphic card displaying contextual automated weather tips.
class WeatherTipsCard extends StatelessWidget {
  final WeatherData? weather;

  const WeatherTipsCard({
    super.key,
    required this.weather,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final tips = WeatherTipsHelper.getTips(weather);

    return GlassCard(
      height: 140,
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb_rounded, color: Colors.amberAccent, size: 20),
              const SizedBox(width: 8),
              Text(
                'REKOMENDASI & TIPS CUACA',
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.6),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: tips.map((tip) {
                return Row(
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, color: Colors.cyanAccent, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tip,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
