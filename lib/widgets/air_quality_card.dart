import 'package:flutter/material.dart';
import 'glass_card.dart';

/// Glassmorphic card displaying Air Quality Index (AQI), status, and progress indicator.
class AirQualityCard extends StatelessWidget {
  final int aqi;
  final String status;

  const AirQualityCard({
    super.key,
    required this.aqi,
    required this.status,
  });

  Color _getAqiColor() {
    if (aqi <= 50) return Colors.greenAccent;
    if (aqi <= 100) return Colors.amberAccent;
    if (aqi <= 150) return Colors.orangeAccent;
    return Colors.deepOrangeAccent;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final aqiColor = _getAqiColor();
    final progress = (aqi / 300.0).clamp(0.0, 1.0);

    return GlassCard(
      height: 170,
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.air_rounded, color: aqiColor, size: 20),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'KUALITAS UDARA',
                        style: TextStyle(
                          color: textColor.withValues(alpha: 0.6),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: aqiColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: aqiColor.withValues(alpha: 0.4)),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: aqiColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$aqi',
                style: TextStyle(
                  color: textColor,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'AQI (US)',
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.5),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: textColor.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(aqiColor),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                aqi <= 50 
                    ? 'Kualitas udara sangat baik dan sehat.' 
                    : 'Disarankan memakai masker untuk kelompok sensitif.',
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.6),
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
