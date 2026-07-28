import 'package:flutter/material.dart';
import 'glass_card.dart';

/// Glassmorphic card displaying Sun arc telemetry, Sunrise/Sunset, and Moon phase info.
class SunMoonCard extends StatelessWidget {
  final String sunrise;
  final String sunset;
  final String daylightDuration;
  final String moonPhase;
  final String moonrise;
  final String moonset;

  const SunMoonCard({
    super.key,
    required this.sunrise,
    required this.sunset,
    required this.daylightDuration,
    required this.moonPhase,
    required this.moonrise,
    required this.moonset,
  });

  String _formatTime(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final formattedSunrise = _formatTime(sunrise);
    final formattedSunset = _formatTime(sunset);

    return GlassCard(
      height: 220,
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.wb_twilight_rounded, color: Colors.orangeAccent, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'MATAHARI & BULAN',
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.6),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orangeAccent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.4)),
                ),
                child: Text(
                  'Siang: $daylightDuration',
                  style: const TextStyle(
                    color: Colors.orangeAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          // Sun Info Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetricItem(context, 'TERBIT', formattedSunrise, Icons.wb_sunny_outlined, Colors.amberAccent),
              Container(height: 36, width: 1, color: textColor.withValues(alpha: 0.15)),
              _buildMetricItem(context, 'TERBENAM', formattedSunset, Icons.nights_stay_outlined, Colors.deepOrangeAccent),
            ],
          ),

          const Divider(color: Colors.white10, height: 1),

          // Moon Info Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetricItem(context, 'FASA BULAN', moonPhase, Icons.brightness_3_rounded, Colors.purpleAccent),
              Container(height: 36, width: 1, color: textColor.withValues(alpha: 0.15)),
              _buildMetricItem(context, 'MOONSET', moonset, Icons.bedtime_rounded, Colors.indigoAccent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: textColor.withValues(alpha: 0.5),
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                color: textColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
