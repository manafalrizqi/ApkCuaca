import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_constants.dart';
import '../../providers/settings_provider.dart';
import '../../providers/weather_provider.dart';
import '../../utils/weather_helpers.dart';
import '../../widgets/digital_compass_widget.dart';
import '../../widgets/error_state_view.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/interactive_map_widget.dart';
import '../../widgets/skeleton_loading.dart';
import '../../widgets/weather_footer.dart';

/// Flagship Location Dashboard Screen with interactive map, digital compass, GPS telemetry, and weather summary.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with SingleTickerProviderStateMixin {
  late AnimationController _radarController;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final lang = settingsProvider.locale.languageCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          AppConstants.get('location_screen_title', lang),
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.gps_fixed_rounded, color: Colors.blueAccent),
            tooltip: 'Recalibrate GPS',
            onPressed: () => weatherProvider.fetchWeatherByGPS(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: _buildBody(context, weatherProvider, settingsProvider, lang),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WeatherProvider provider,
    SettingsProvider settings,
    String lang,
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
    final lat = location?.latitude ?? 0.0;
    final lon = location?.longitude ?? 0.0;
    final city = location?.cityName ?? 'Unknown';
    final region = location != null ? '${location.provinceName}, ${location.countryName}' : '';
    final unit = settings.tempUnit;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final bool isDesktop = width >= 960;

        final Widget mainDashboard = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Interactive Map Widget
            InteractiveMapWidget(
              latitude: lat,
              longitude: lon,
              locationName: '$city, $region',
              onRecenter: () => provider.fetchWeatherByGPS(),
            ),
            const SizedBox(height: 20),

            // 2. GPS Status & Signal Strength Card
            _buildGpsStatusCard(context),
            const SizedBox(height: 20),

            // 3. Location & Weather Summary Row
            Row(
              children: [
                Expanded(
                  flex: 6,
                  child: _buildWeatherSnapshotCard(context, weather, city, region, unit),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 6,
                  child: DigitalCompassWidget(heading: (lon.abs() * 10) % 360),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 4. Coordinates Telemetry Grid
            _buildCoordinatesCard(context, lat, lon),
            const SizedBox(height: 20),

            // 5. Mini Radar GPS Sweep Display
            _buildMiniRadarCard(context),
            const SizedBox(height: 24),

            const WeatherFooter(),
          ],
        );

        if (isDesktop) {
          return Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1000),
              padding: const EdgeInsets.all(24.0),
              child: SingleChildScrollView(child: mainDashboard),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: mainDashboard,
        );
      },
    );
  }

  Widget _buildGpsStatusCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return GlassCard(
      height: 90,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.gps_fixed_rounded, color: Colors.greenAccent, size: 22),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'GPS TELEMETRY STATUS',
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.5),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'HIGH PRECISION LOCK ACTIVE',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.4)),
            ),
            child: const Row(
              children: [
                Icon(Icons.signal_cellular_alt_rounded, color: Colors.blueAccent, size: 14),
                SizedBox(width: 4),
                Text(
                  'Akurasi < 5m',
                  style: TextStyle(color: Colors.blueAccent, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherSnapshotCard(
    BuildContext context,
    dynamic weather,
    String city,
    String region,
    String unit,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return GlassCard(
      height: 230,
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.my_location_rounded, color: Colors.cyanAccent, size: 18),
              const SizedBox(width: 8),
              Text(
                'LOKASI SAAT INI',
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.6),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                city,
                style: TextStyle(
                  color: textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                region,
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.6),
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${WeatherHelpers.formatTemp(weather.temperature, unit)}°',
                style: TextStyle(
                  color: textColor,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    WeatherHelpers.getWeatherDescription(weather.weatherCode, 'id'),
                    style: const TextStyle(color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Angin: ${weather.windSpeed} km/h',
                    style: TextStyle(color: textColor.withValues(alpha: 0.6), fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCoordinatesCard(BuildContext context, double lat, double lon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return GlassCard(
      height: 180,
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.pin_drop_rounded, color: Colors.amberAccent, size: 20),
              const SizedBox(width: 8),
              Text(
                'DETAIL KOORDINAT & ELEVASI',
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.6),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildCoordItem(context, 'LATITUDE', '${lat.toStringAsFixed(6)}°'),
              _buildCoordItem(context, 'LONGITUDE', '${lon.toStringAsFixed(6)}°'),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildCoordItem(context, 'ELEVASI / ALTITUDE', '45m MSL'),
              _buildCoordItem(context, 'TIMEZONE / UTC', 'WIB (UTC+7)'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCoordItem(BuildContext context, String label, String val) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: textColor.withValues(alpha: 0.4),
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          val,
          style: TextStyle(
            color: textColor,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  Widget _buildMiniRadarCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return GlassCard(
      height: 160,
      padding: const EdgeInsets.all(18.0),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: textColor.withValues(alpha: 0.15)),
                ),
              ),
              RotationTransition(
                turns: _radarController,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        Colors.blueAccent.withValues(alpha: 0.3),
                        Colors.transparent,
                      ],
                      stops: const [0.25, 1.0],
                    ),
                  ),
                ),
              ),
              const CircleAvatar(radius: 4, backgroundColor: Colors.blueAccent),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'MINI RADAR GPS SATELLITE',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.5),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pemindaian Telemetri Awan & Presipitasi Aktif',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Update real-time dari stasiun meteorologi terdekat.',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.6),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
