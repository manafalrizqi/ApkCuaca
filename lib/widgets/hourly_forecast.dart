import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../constants/app_constants.dart';
import '../models/weather_data.dart';
import '../themes/app_themes.dart';
import '../utils/weather_helpers.dart';
import 'glass_card.dart';

/// Horizontal scroll component mapping hourly forecast changes.
class HourlyForecastWidget extends StatelessWidget {
  final List<HourlyForecast> hourlyList;
  final String tempUnit;
  final String langCode;

  const HourlyForecastWidget({
    super.key,
    required this.hourlyList,
    required this.tempUnit,
    required this.langCode,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            AppConstants.get('hourly_forecast', langCode),
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: hourlyList.length,
            itemBuilder: (context, index) {
              final forecast = hourlyList[index];
              final isCurrentHour = index == 0;
              final hourText = isCurrentHour 
                  ? (langCode == 'id' ? 'Sekarang' : 'Now') 
                  : WeatherHelpers.formatTime(forecast.time);

              // Determine night/day for this specific hour
              // Simple heuristic: hour between 6am and 6pm is day
              final isHourNight = forecast.time.hour < 6 || forecast.time.hour > 18;
              final iconPath = AppThemes.getWeatherIconPath(forecast.weatherCode, isNight: isHourNight);

              return Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: GlassCard(
                  width: 70,
                  height: 120,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  borderRadius: 20,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Time representation
                      Text(
                        hourText,
                        style: TextStyle(
                          color: isCurrentHour ? textColor : textColor.withValues(alpha: 0.7),
                          fontSize: 11,
                          fontWeight: isCurrentHour ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      
                      // Weather SVG Icon
                      SvgPicture.asset(
                        iconPath,
                        width: 28,
                        height: 28,
                        fit: BoxFit.contain,
                      ),
                      
                      // Temperature
                      Text(
                        WeatherHelpers.formatTemperature(forecast.temperature, tempUnit),
                        style: TextStyle(
                          color: textColor,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
