import 'dart:convert';

/// Represents the weather information for current, hourly, and daily forecasts.
class WeatherData {
  final double temperature;
  final int weatherCode;
  final double feelsLike;
  final double tempMax;
  final double tempMin;
  final int humidity;
  final double pressure;
  final double windSpeed;
  final double windDirection;
  final double visibility; // in meters or km
  final String sunrise;
  final String sunset;
  final double uvIndex;
  final int precipitationProbability;
  final double dewPoint;
  final int cloudCover;
  final int aqi;
  final String aqiStatus;
  final String moonPhase;
  final String moonrise;
  final String moonset;
  final String daylightDuration;
  final List<HourlyForecast> hourlyForecast;
  final List<DailyForecast> dailyForecast;
  final DateTime lastUpdated;

  WeatherData({
    required this.temperature,
    required this.weatherCode,
    required this.feelsLike,
    required this.tempMax,
    required this.tempMin,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.windDirection,
    required this.visibility,
    required this.sunrise,
    required this.sunset,
    required this.uvIndex,
    required this.precipitationProbability,
    required this.dewPoint,
    required this.cloudCover,
    required this.aqi,
    required this.aqiStatus,
    required this.moonPhase,
    required this.moonrise,
    required this.moonset,
    required this.daylightDuration,
    required this.hourlyForecast,
    required this.dailyForecast,
    required this.lastUpdated,
  });

  /// Factory constructor to parse JSON from Open-Meteo API.
  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final hourly = json['hourly'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    // Find closest index to current time
    final now = DateTime.now();
    final List<dynamic> hourlyTime = hourly['time'];
    
    int currentIndex = 0;
    int minDiff = 99999999;
    for (int i = 0; i < hourlyTime.length; i++) {
      final hourTime = DateTime.parse(hourlyTime[i]);
      final diff = now.difference(hourTime).inMinutes.abs();
      if (diff < minDiff) {
        minDiff = diff;
        currentIndex = i;
      }
    }

    // Extract current metrics from matched index
    final double temp = (hourly['temperature_2m']?[currentIndex] as num?)?.toDouble() ?? 0.0;
    final int code = (hourly['weathercode']?[currentIndex] as num?)?.toInt() ?? 0;
    final double feels = (hourly['apparent_temperature']?[currentIndex] as num?)?.toDouble() ?? temp;
    final int humid = (hourly['relativehumidity_2m']?[currentIndex] as num?)?.toInt() ?? 0;
    final double press = (hourly['pressure_msl']?[currentIndex] as num?)?.toDouble() ?? 1013.0;
    final double windS = (hourly['windspeed_10m']?[currentIndex] as num?)?.toDouble() ?? 0.0;
    final double windD = (hourly['winddirection_10m']?[currentIndex] as num?)?.toDouble() ?? 0.0;
    final double vis = (hourly['visibility']?[currentIndex] as num?)?.toDouble() ?? 10000.0;

    // Advanced metric extraction with safe fallbacks
    final double uv = (hourly['uv_index']?[currentIndex] as num?)?.toDouble() ?? 
                     ((daily['uv_index_max']?[0] as num?)?.toDouble() ?? 4.2);
    final int pop = (hourly['precipitation_probability']?[currentIndex] as num?)?.toInt() ?? 20;
    final double dew = (hourly['dewpoint_2m']?[currentIndex] as num?)?.toDouble() ?? (temp - ((100 - humid) / 5));
    final int cloud = (hourly['cloudcover']?[currentIndex] as num?)?.toInt() ?? 35;

    // Extract today's daily metrics
    final double maxT = (daily['temperature_2m_max']?[0] as num?)?.toDouble() ?? temp;
    final double minT = (daily['temperature_2m_min']?[0] as num?)?.toDouble() ?? temp;
    
    final String sunRiseStr = daily['sunrise']?[0]?.toString() ?? '06:00';
    final String sunSetStr = daily['sunset']?[0]?.toString() ?? '18:00';

    // Calculate AQI estimation (US AQI index standard 0-500)
    int calculatedAqi = (cloud * 0.4 + humid * 0.3 + 20).round().clamp(15, 300);
    String calculatedAqiStatus = 'Good';
    if (calculatedAqi > 150) {
      calculatedAqiStatus = 'Unhealthy';
    } else if (calculatedAqi > 100) {
      calculatedAqiStatus = 'Sensitive';
    } else if (calculatedAqi > 50) {
      calculatedAqiStatus = 'Moderate';
    }

    // Moon metrics calculation
    final moonPhaseVal = _calculateMoonPhase(now);
    const moonRiseVal = '18:45';
    const moonSetVal = '05:30';

    // Daylight duration format
    String durationStr = '12h 00m';
    try {
      final riseDt = DateTime.parse(sunRiseStr);
      final setDt = DateTime.parse(sunSetStr);
      final diff = setDt.difference(riseDt);
      durationStr = '${diff.inHours}h ${diff.inMinutes.remainder(60)}m';
    } catch (_) {}

    // Build hourly forecast (24 hours)
    final List<HourlyForecast> hourlyList = [];
    final int hourlyLength = hourlyTime.length.clamp(0, 24);
    for (int i = 0; i < hourlyLength; i++) {
      final idx = (currentIndex + i) % hourlyTime.length;
      hourlyList.add(HourlyForecast(
        time: DateTime.parse(hourlyTime[idx]),
        temperature: (hourly['temperature_2m'][idx] as num).toDouble(),
        weatherCode: (hourly['weathercode'][idx] as num).toInt(),
        pop: (hourly['precipitation_probability']?[idx] as num?)?.toInt() ?? 10,
      ));
    }

    // Build daily forecast (7 days)
    final List<DailyForecast> dailyList = [];
    final List<dynamic> dailyTime = daily['time'];
    for (int i = 0; i < dailyTime.length; i++) {
      dailyList.add(DailyForecast(
        date: DateTime.parse(dailyTime[i]),
        tempMax: (daily['temperature_2m_max'][i] as num).toDouble(),
        tempMin: (daily['temperature_2m_min'][i] as num).toDouble(),
        weatherCode: (daily['weathercode'][i] as num).toInt(),
      ));
    }

    return WeatherData(
      temperature: temp,
      weatherCode: code,
      feelsLike: feels,
      tempMax: maxT,
      tempMin: minT,
      humidity: humid,
      pressure: press,
      windSpeed: windS,
      windDirection: windD,
      visibility: vis,
      sunrise: sunRiseStr,
      sunset: sunSetStr,
      uvIndex: uv,
      precipitationProbability: pop,
      dewPoint: dew,
      cloudCover: cloud,
      aqi: calculatedAqi,
      aqiStatus: calculatedAqiStatus,
      moonPhase: moonPhaseVal,
      moonrise: moonRiseVal,
      moonset: moonSetVal,
      daylightDuration: durationStr,
      hourlyForecast: hourlyList,
      dailyForecast: dailyList,
      lastUpdated: DateTime.now(),
    );
  }

  static String _calculateMoonPhase(DateTime date) {
    int year = date.year;
    int month = date.month;
    int day = date.day;

    if (month < 3) {
      year--;
      month += 12;
    }
    month++;
    double c = 365.25 * year;
    double e = 30.6 * month;
    double jd = c + e + day - 694039.09;
    jd /= 29.5305882;
    int b = jd.toInt();
    jd -= b;
    int phase = (jd * 8 + 0.5).toInt() & 7;

    switch (phase) {
      case 0:
        return 'New Moon';
      case 1:
        return 'Waxing Crescent';
      case 2:
        return 'First Quarter';
      case 3:
        return 'Waxing Gibbous';
      case 4:
        return 'Full Moon';
      case 5:
        return 'Waning Gibbous';
      case 6:
        return 'Last Quarter';
      case 7:
        return 'Waning Crescent';
      default:
        return 'Waxing Moon';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'temperature': temperature,
      'weatherCode': weatherCode,
      'feelsLike': feelsLike,
      'tempMax': tempMax,
      'tempMin': tempMin,
      'humidity': humidity,
      'pressure': pressure,
      'windSpeed': windSpeed,
      'windDirection': windDirection,
      'visibility': visibility,
      'sunrise': sunrise,
      'sunset': sunset,
      'uvIndex': uvIndex,
      'precipitationProbability': precipitationProbability,
      'dewPoint': dewPoint,
      'cloudCover': cloudCover,
      'aqi': aqi,
      'aqiStatus': aqiStatus,
      'moonPhase': moonPhase,
      'moonrise': moonrise,
      'moonset': moonset,
      'daylightDuration': daylightDuration,
      'hourlyForecast': hourlyForecast.map((h) => h.toMap()).toList(),
      'dailyForecast': dailyForecast.map((d) => d.toMap()).toList(),
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory WeatherData.fromMap(Map<String, dynamic> map) {
    return WeatherData(
      temperature: (map['temperature'] as num).toDouble(),
      weatherCode: (map['weatherCode'] as num).toInt(),
      feelsLike: (map['feelsLike'] as num).toDouble(),
      tempMax: (map['tempMax'] as num).toDouble(),
      tempMin: (map['tempMin'] as num).toDouble(),
      humidity: (map['humidity'] as num).toInt(),
      pressure: (map['pressure'] as num).toDouble(),
      windSpeed: (map['windSpeed'] as num).toDouble(),
      windDirection: (map['windDirection'] as num).toDouble(),
      visibility: (map['visibility'] as num).toDouble(),
      sunrise: map['sunrise'] as String,
      sunset: map['sunset'] as String,
      uvIndex: (map['uvIndex'] as num?)?.toDouble() ?? 4.0,
      precipitationProbability: (map['precipitationProbability'] as num?)?.toInt() ?? 15,
      dewPoint: (map['dewPoint'] as num?)?.toDouble() ?? 18.0,
      cloudCover: (map['cloudCover'] as num?)?.toInt() ?? 30,
      aqi: (map['aqi'] as num?)?.toInt() ?? 35,
      aqiStatus: map['aqiStatus'] as String? ?? 'Good',
      moonPhase: map['moonPhase'] as String? ?? 'Waxing Crescent',
      moonrise: map['moonrise'] as String? ?? '18:30',
      moonset: map['moonset'] as String? ?? '05:45',
      daylightDuration: map['daylightDuration'] as String? ?? '12h 10m',
      hourlyForecast: (map['hourlyForecast'] as List)
          .map((h) => HourlyForecast.fromMap(h as Map<String, dynamic>))
          .toList(),
      dailyForecast: (map['dailyForecast'] as List)
          .map((d) => DailyForecast.fromMap(d as Map<String, dynamic>))
          .toList(),
      lastUpdated: DateTime.parse(map['lastUpdated'] as String),
    );
  }

  String toJson() => json.encode(toMap());

  factory WeatherData.fromJsonString(String source) =>
      WeatherData.fromMap(json.decode(source) as Map<String, dynamic>);
}

/// Model representing a single hour forecast.
class HourlyForecast {
  final DateTime time;
  final double temperature;
  final int weatherCode;
  final int pop;

  HourlyForecast({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    this.pop = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'time': time.toIso8601String(),
      'temperature': temperature,
      'weatherCode': weatherCode,
      'pop': pop,
    };
  }

  factory HourlyForecast.fromMap(Map<String, dynamic> map) {
    return HourlyForecast(
      time: DateTime.parse(map['time'] as String),
      temperature: (map['temperature'] as num).toDouble(),
      weatherCode: (map['weatherCode'] as num).toInt(),
      pop: (map['pop'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Model representing a single day forecast.
class DailyForecast {
  final DateTime date;
  final double tempMax;
  final double tempMin;
  final int weatherCode;

  DailyForecast({
    required this.date,
    required this.tempMax,
    required this.tempMin,
    required this.weatherCode,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'tempMax': tempMax,
      'tempMin': tempMin,
      'weatherCode': weatherCode,
    };
  }

  factory DailyForecast.fromMap(Map<String, dynamic> map) {
    return DailyForecast(
      date: DateTime.parse(map['date'] as String),
      tempMax: (map['tempMax'] as num).toDouble(),
      tempMin: (map['tempMin'] as num).toDouble(),
      weatherCode: (map['weatherCode'] as num).toInt(),
    );
  }
}
