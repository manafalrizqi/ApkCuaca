import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../constants/app_constants.dart';
import '../models/weather_data.dart';
import '../themes/app_themes.dart';
import '../utils/weather_helpers.dart';
import 'glass_card.dart';

/// Renders the weekly forecast block.
class WeeklyForecastWidget extends StatelessWidget {
  final List<DailyForecast> dailyList;
  final String tempUnit;
  final String langCode;

  const WeeklyForecastWidget({
    super.key,
    required this.dailyList,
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
            AppConstants.get('weekly_forecast', langCode),
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        
        // Display inside a single, unifying GlassCard container
        GlassCard(
          height: (dailyList.length * 48.0) + 16.0, // Calculate appropriate vertical size
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: dailyList.length,
            separatorBuilder: (context, index) => const Divider(color: Colors.white10, height: 1),
            itemBuilder: (context, index) {
              final forecast = dailyList[index];
              final isToday = index == 0;
              
              final dayLabel = isToday 
                  ? (langCode == 'id' ? 'Hari Ini' : 'Today') 
                  : WeatherHelpers.formatShortDay(forecast.date, langCode);
                  
              final iconPath = AppThemes.getWeatherIconPath(forecast.weatherCode, isNight: false);

              return SizedBox(
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Day name
                    Expanded(
                      flex: 3,
                      child: Text(
                        dayLabel,
                        style: TextStyle(
                          color: isToday ? textColor : textColor.withValues(alpha: 0.7),
                          fontSize: 14,
                          fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                    
                    // Weather icon
                    Expanded(
                      flex: 2,
                      child: Center(
                        child: SvgPicture.asset(
                          iconPath,
                          width: 24,
                          height: 24,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    
                    // Temp min / max bar alignment
                    Expanded(
                      flex: 5,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            WeatherHelpers.formatTemperature(forecast.tempMin, tempUnit),
                            style: TextStyle(
                              color: textColor.withValues(alpha: 0.5),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Custom slider representation of max/min temperature range
                          Container(
                            width: 60,
                            height: 4,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Colors.blueAccent, Colors.redAccent],
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            WeatherHelpers.formatTemperature(forecast.tempMax, tempUnit),
                            style: TextStyle(
                              color: textColor,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
