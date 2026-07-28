import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../constants/app_constants.dart';
import '../models/weather_data.dart';
import '../themes/app_themes.dart';
import '../utils/weather_helpers.dart';
import 'glass_card.dart';

/// Glassmorphic Card displaying principal current weather metrics.
class MainWeatherCard extends StatelessWidget {
  final WeatherData weather;
  final String tempUnit;
  final String langCode;

  const MainWeatherCard({
    super.key,
    required this.weather,
    required this.tempUnit,
    required this.langCode,
  });

  @override
  Widget build(BuildContext context) {
    final isNight = WeatherHelpers.isNight(weather);
    final iconPath = AppThemes.getWeatherIconPath(weather.weatherCode, isNight: isNight);
    final conditionText = AppThemes.getWeatherConditionText(weather.weatherCode, langCode);
    final textColor = Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black;

    return GlassCard(
      height: 200,
      child: Row(
        children: [
          // Left side: Weather description and temperatures
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Temperature Text
                Text(
                  WeatherHelpers.formatTemperature(weather.temperature, tempUnit),
                  style: TextStyle(
                    color: textColor,
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                    height: 1.1,
                  ),
                ),
                
                // Weather Condition Label
                Text(
                  conditionText,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),

                // Feels Like Label
                Text(
                  '${AppConstants.get('feels_like', langCode)}: ${WeatherHelpers.formatTemperature(weather.feelsLike, tempUnit)}',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.7),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),

                // Min & Max Temperature row
                Row(
                  children: [
                    Icon(
                      Icons.arrow_upward_rounded,
                      color: Colors.redAccent.withValues(alpha: 0.9),
                      size: 14,
                    ),
                    Text(
                      ' ${WeatherHelpers.formatTemperature(weather.tempMax, tempUnit)}',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      Icons.arrow_downward_rounded,
                      color: Colors.blueAccent.withValues(alpha: 0.9),
                      size: 14,
                    ),
                    Text(
                      ' ${WeatherHelpers.formatTemperature(weather.tempMin, tempUnit)}',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Right side: Large graphic weather illustration
          Expanded(
            flex: 4,
            child: Center(
              child: SvgPicture.asset(
                iconPath,
                width: 90,
                height: 90,
                fit: BoxFit.contain,
              )
                  .animate()
                  .scale(duration: 600.ms, curve: Curves.easeOutBack)
                  .animate(onPlay: (controller) => controller.repeat(reverse: true))
                  .slideY(begin: 0, end: -0.06, duration: 2500.ms, curve: Curves.easeInOut),
            ),
          ),
        ],
      ),
    );
  }
}
