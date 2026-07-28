import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_constants.dart';
import '../../models/weather_data.dart';
import '../../models/location_data.dart';
import '../../providers/settings_provider.dart';
import '../../providers/weather_provider.dart';
import '../../utils/weather_helpers.dart';
import '../../widgets/air_quality_card.dart';
import '../../widgets/error_state_view.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/hourly_forecast.dart';
import '../../widgets/main_weather_card.dart';
import '../../widgets/skeleton_loading.dart';
import '../../widgets/sun_moon_card.dart';
import '../../widgets/temp_chart_widget.dart';
import '../../widgets/uv_index_card.dart';
import '../../widgets/weather_footer.dart';
import '../../widgets/weather_header.dart';
import '../../widgets/weather_info_tile.dart';
import '../../widgets/weather_tips_card.dart';
import '../../widgets/weekly_chart_widget.dart';
import '../../widgets/weekly_forecast.dart';

/// Landing page featuring responsive layout adapters, offline support banners, flagship charts, and weather grids.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final lang = settingsProvider.locale.languageCode;
    final unit = settingsProvider.tempUnit;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            tooltip: AppConstants.get('retry', lang),
            onPressed: () => weatherProvider.fetchWeatherByGPS(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: Colors.blueGrey,
          backgroundColor: Colors.white,
          onRefresh: () => weatherProvider.fetchWeatherByGPS(),
          child: _buildBody(context, weatherProvider, settingsProvider, lang, unit),
        ),
      ),
    );
  }

  /// Builds UI content depending on provider fetch state.
  Widget _buildBody(
    BuildContext context,
    WeatherProvider provider,
    SettingsProvider settings,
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
    final location = provider.locationData;
    final showCacheBanner = provider.status == WeatherStatus.cacheLoaded || provider.isOffline;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;

        if (width < 600) {
          // --- MOBILE LAYOUT (Vertical Stack) ---
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showCacheBanner) _buildOfflineBanner(context, lang),
                  WeatherHeader(location: location),
                  const SizedBox(height: 20),
                  MainWeatherCard(weather: weather, tempUnit: unit, langCode: lang),
                  const SizedBox(height: 20),
                  WeatherTipsCard(weather: weather),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(child: AirQualityCard(aqi: weather.aqi, status: weather.aqiStatus)),
                      const SizedBox(width: 14),
                      Expanded(child: UvIndexCard(uvIndex: weather.uvIndex)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  HourlyForecastWidget(hourlyList: weather.hourlyForecast, tempUnit: unit, langCode: lang),
                  const SizedBox(height: 20),
                  TempChartWidget(hourlyForecast: weather.hourlyForecast),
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
                  const SizedBox(height: 20),
                  _buildMetricsTitle(context, lang),
                  const SizedBox(height: 12),
                  _buildMetricsGrid(weather, location, lang, unit, columnsCount: 2),
                  const SizedBox(height: 24),
                  const WeatherFooter(),
                ],
              ),
            ),
          );
        } else if (width < 960) {
          // --- TABLET LAYOUT (2 Columns) ---
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  if (showCacheBanner) _buildOfflineBanner(context, lang),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            WeatherHeader(location: location),
                            const SizedBox(height: 20),
                            MainWeatherCard(weather: weather, tempUnit: unit, langCode: lang),
                            const SizedBox(height: 20),
                            WeatherTipsCard(weather: weather),
                            const SizedBox(height: 20),
                            AirQualityCard(aqi: weather.aqi, status: weather.aqiStatus),
                            const SizedBox(height: 20),
                            HourlyForecastWidget(hourlyList: weather.hourlyForecast, tempUnit: unit, langCode: lang),
                            const SizedBox(height: 20),
                            TempChartWidget(hourlyForecast: weather.hourlyForecast),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            UvIndexCard(uvIndex: weather.uvIndex),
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
                            const SizedBox(height: 20),
                            _buildMetricsTitle(context, lang),
                            const SizedBox(height: 12),
                            _buildMetricsGrid(weather, location, lang, unit, columnsCount: 2),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const WeatherFooter(),
                ],
              ),
            ),
          );
        } else {
          // --- DESKTOP / WEB DASHBOARD LAYOUT ---
          return Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1200),
              padding: const EdgeInsets.all(32.0),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    if (showCacheBanner) _buildOfflineBanner(context, lang),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              WeatherHeader(location: location),
                              const SizedBox(height: 20),
                              MainWeatherCard(weather: weather, tempUnit: unit, langCode: lang),
                              const SizedBox(height: 20),
                              WeatherTipsCard(weather: weather),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(child: AirQualityCard(aqi: weather.aqi, status: weather.aqiStatus)),
                                  const SizedBox(width: 14),
                                  Expanded(child: UvIndexCard(uvIndex: weather.uvIndex)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 28),
                        Expanded(
                          flex: 8,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: HourlyForecastWidget(hourlyList: weather.hourlyForecast, tempUnit: unit, langCode: lang)),
                                ],
                              ),
                              const SizedBox(height: 20),
                              TempChartWidget(hourlyForecast: weather.hourlyForecast),
                              const SizedBox(height: 20),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: WeeklyForecastWidget(dailyList: weather.dailyForecast, tempUnit: unit, langCode: lang)),
                                  const SizedBox(width: 20),
                                  Expanded(child: WeeklyChartWidget(dailyForecast: weather.dailyForecast)),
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
                              const SizedBox(height: 20),
                              _buildMetricsTitle(context, lang),
                              const SizedBox(height: 12),
                              _buildMetricsGrid(weather, location, lang, unit, columnsCount: 4),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const WeatherFooter(),
                  ],
                ),
              ),
            ),
          );
        }
      },
    );
  }

  Widget _buildMetricsTitle(BuildContext context, String lang) {
    final textColor = Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black;
    return Text(
      'DETAIL CUACA LENGKAP',
      style: TextStyle(
        color: textColor.withValues(alpha: 0.6),
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildMetricsGrid(
    WeatherData weather,
    LocationData? location,
    String lang,
    String unit, {
    required int columnsCount,
  }) {
    final metrics = [
      {
        'icon': Icons.water_drop_rounded,
        'label': AppConstants.get('humidity', lang),
        'value': '${weather.humidity}%',
        'subtitle': 'Kelembapan Udara',
      },
      {
        'icon': Icons.compress_rounded,
        'label': AppConstants.get('pressure', lang),
        'value': '${weather.pressure.round()} hPa',
        'subtitle': 'Tekanan Atmosfer',
      },
      {
        'icon': Icons.air_rounded,
        'label': AppConstants.get('wind_speed', lang),
        'value': '${weather.windSpeed.toStringAsFixed(1)} km/h',
        'subtitle': 'Arah: ${weather.windDirection.round()}°',
      },
      {
        'icon': Icons.umbrella_rounded,
        'label': 'Peluang Hujan',
        'value': '${weather.precipitationProbability}%',
        'subtitle': 'Presipitasi',
      },
      {
        'icon': Icons.visibility_rounded,
        'label': AppConstants.get('visibility', lang),
        'value': '${(weather.visibility / 1000).toStringAsFixed(1)} km',
        'subtitle': 'Jarak Pandang',
      },
      {
        'icon': Icons.thermostat_rounded,
        'label': AppConstants.get('feels_like', lang),
        'value': '${WeatherHelpers.formatTemp(weather.feelsLike, unit)}°',
        'subtitle': 'Suhu Semu',
      },
      {
        'icon': Icons.opacity_rounded,
        'label': 'Titik Embun',
        'value': '${weather.dewPoint.round()}°C',
        'subtitle': 'Dew Point',
      },
      {
        'icon': Icons.cloud_rounded,
        'label': 'Tutupan Awan',
        'value': '${weather.cloudCover}%',
        'subtitle': 'Cloud Cover',
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columnsCount,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 1.35,
      ),
      itemCount: metrics.length,
      itemBuilder: (context, index) {
        final item = metrics[index];
        return WeatherInfoTile(
          icon: item['icon'] as IconData,
          label: item['label'] as String,
          value: item['value'] as String,
          subtitle: item['subtitle'] as String?,
        );
      },
    );
  }

  Widget _buildOfflineBanner(BuildContext context, String lang) {
    final textColor = Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        borderRadius: 16,
        child: Row(
          children: [
            const Icon(Icons.cloud_off_rounded, color: Colors.orangeAccent, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppConstants.get('cache_tag', lang),
                style: TextStyle(
                  color: textColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
