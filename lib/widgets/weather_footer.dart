import 'package:flutter/material.dart';

/// Clean, modern footer card displaying credits, open-meteo provider tag, and build version.
class WeatherFooter extends StatelessWidget {
  const WeatherFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_sync_rounded, size: 20, color: Colors.blueAccent),
              const SizedBox(width: 8),
              Text(
                'Weather Location Pro',
                style: TextStyle(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'v1.0.0',
                  style: TextStyle(
                    color: Colors.blueAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Powered by Open-Meteo API & OpenStreetMap',
            style: TextStyle(
              color: textColor.withValues(alpha: 0.5),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Developed by Abdul Manaf & Melinda • XII RPL 1',
            style: TextStyle(
              color: textColor.withValues(alpha: 0.6),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
