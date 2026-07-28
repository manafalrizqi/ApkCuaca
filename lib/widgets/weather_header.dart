import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/location_data.dart';
import '../providers/settings_provider.dart';
import '../utils/weather_helpers.dart';

/// App Header displaying real-time clock, calendar dates, and location details.
class WeatherHeader extends StatefulWidget {
  final LocationData? location;

  const WeatherHeader({
    super.key,
    required this.location,
  });

  @override
  State<WeatherHeader> createState() => _WeatherHeaderState();
}

class _WeatherHeaderState extends State<WeatherHeader> {
  late DateTime _currentTime;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    
    // Ticks clock every second to keep time accurate
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final lang = settings.locale.languageCode;
    final textColor = Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black;

    // Build location string
    final city = widget.location?.cityName ?? 'Loading location...';
    final region = widget.location != null
        ? '${widget.location!.provinceName}, ${widget.location!.countryName}'
        : 'Locating via GPS...';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Localized Greeting
            Text(
              WeatherHelpers.getGreeting(lang),
              style: TextStyle(
                color: textColor.withValues(alpha: 0.7),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            
            // Real-time ticking Clock
            Text(
              WeatherHelpers.formatTime(_currentTime),
              style: TextStyle(
                color: textColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        
        // City Name
        Text(
          city,
          style: TextStyle(
            color: textColor,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        
        // Province & Country
        Text(
          region,
          style: TextStyle(
            color: textColor.withValues(alpha: 0.6),
            fontSize: 14,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        
        // Formatted Full Date
        const SizedBox(height: 8),
        Text(
          WeatherHelpers.formatDate(_currentTime, lang),
          style: TextStyle(
            color: textColor.withValues(alpha: 0.4),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
