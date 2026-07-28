import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_constants.dart';
import '../../providers/settings_provider.dart';
import '../../providers/weather_provider.dart';
import '../../widgets/air_quality_card.dart';
import '../../widgets/error_state_view.dart';
import '../../widgets/hourly_forecast.dart';
import '../../widgets/skeleton_loading.dart';
import '../../widgets/sun_moon_card.dart';
import '../../widgets/temp_chart_widget.dart';
import '../../widgets/uv_index_card.dart';
import '../../widgets/weather_footer.dart';
import '../../widgets/weather_tips_card.dart';
import '../../widgets/weekly_chart_widget.dart';
import '../../widgets/weekly_forecast.dart';

/// Forecast screen rendering detailed 24-hour, 7-day reports, charts, AQI, UV, and weather advice.
class ForecastScreen extends StatelessWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final lang = settingsProvider.locale.languageCode;
    final unit = settingsProvider.tempUnit;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          AppConstants.get('nav_forecast', lang),
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: _buildBody(context, weatherProvider, lang, unit),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WeatherProvider provider,
    String lang,
    String unit,
  ) {
    if (provider.status == WeatherStatus.loading || provider.status == WeatherStatus.initial) {
      return const SkeletonLoading();
    }

    if (provider.status == WeatherStatus.error) {
      return ErrorStateView(
        errorType: provider.errorMessage,
        onRetry: provider.retry,
      );
    }

    final weather = provider.weatherData!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;

        if (width >= 960) {
          // Desktop / Web View
          return Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1100),
              padding: const EdgeInsets.all(24.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    WeatherTipsCard(weather: weather),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            children: [
                              HourlyForecastWidget(hourlyList: weather.hourlyForecast, tempUnit: unit, langCode: lang),
                              const SizedBox(height: 20),
                              TempChartWidget(hourlyForecast: weather.hourlyForecast),
                              const SizedBox(height: 20),
                              AirQualityCard(aqi: weather.aqi, status: weather.aqiStatus),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 6,
                          child: Column(
                            children: [
                              WeeklyForecastWidget(dailyList: weather.dailyForecast, tempUnit: unit, langCode: lang),
                              const SizedBox(height: 20),
                              WeeklyChartWidget(dailyForecast: weather.dailyForecast),
                              const SizedBox(height: 20),
                              UvIndexCard(uvIndex: weather.uvIndex),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SunMoonCard(
                      sunrise: weather.sunrise,
                      sunset: weather.sunset,
                      daylightDuration: weather.daylightDuration,
                      moonPhase: weather.moonPhase,
                      moonrise: weather.moonrise,
                      moonset: weather.moonset,
                    ),
                    const SizedBox(height: 24),
                    const WeatherFooter(),
                  ],
                ),
              ),
            ),
          );
        }

        // Mobile & Tablet Layout
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WeatherTipsCard(weather: weather),
                const SizedBox(height: 20),
                HourlyForecastWidget(hourlyList: weather.hourlyForecast, tempUnit: unit, langCode: lang),
                const SizedBox(height: 20),
                TempChartWidget(hourlyForecast: weather.hourlyForecast),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: AirQualityCard(aqi: weather.aqi, status: weather.aqiStatus)),
                    const SizedBox(width: 14),
                    Expanded(child: UvIndexCard(uvIndex: weather.uvIndex)),
                  ],
                ),
                const SizedBox(height: 20),
                WeeklyForecastWidget(dailyList: weather.dailyForecast, tempUnit: unit, langCode: lang),
                const SizedBox(height: 20),
                WeeklyChartWidget(dailyForecast: weather.dailyForecast),
                const SizedBox(height: 20),
                SunMoonCard(
                  sunrise: weather.sunrise,
                  sunset: weather.sunset,
                  daylightDuration: weather.daylightDuration,
                  moonPhase: weather.moonPhase,
                  moonrise: weather.moonrise,
                  moonset: weather.moonset,
                ),
                const SizedBox(height: 24),
                const WeatherFooter(),
              ],
            ),
          ),
        );
      },
    );
  }
}
