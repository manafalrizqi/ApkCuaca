import '../models/weather_data.dart';

/// Helper generating context-aware weather advice based on live metrics.
class WeatherTipsHelper {
  static List<String> getTips(WeatherData? weather) {
    if (weather == null) {
      return [
        'Sedang memperbarui data cuaca terkini untuk lokasi Anda.',
      ];
    }

    final List<String> tips = [];
    final code = weather.weatherCode;
    final pop = weather.precipitationProbability;
    final uv = weather.uvIndex;
    final temp = weather.temperature;

    // Rain / Precipitation Advice
    if (pop > 40 || (code >= 51 && code <= 99)) {
      tips.add('Jangan lupa membawa payung atau jas hujan hari ini.');
    } else {
      tips.add('Cuaca cukup bersahabat untuk beraktivitas di luar rumah.');
    }

    // Sun / UV Index Advice
    if (uv >= 6.0) {
      tips.add('Indeks UV tinggi! Gunakan sunscreen dan kacamata hitam.');
      tips.add('Hindari paparan sinar matahari langsung di siang hari.');
    } else if (uv >= 3.0) {
      tips.add('Gunakan tabir surya jika beraktivitas lama di luar.');
    }

    // Temperature Advice
    if (temp >= 33.0) {
      tips.add('Suhu cukup panas. Perbanyak minum air putih untuk cegah dehidrasi.');
    } else if (temp <= 18.0) {
      tips.add('Udara terbilang dingin. Gunakan pakaian hangat atau jaket.');
    }

    // Default fallback tip
    if (tips.length < 2) {
      tips.add('Pantau perkiraan cuaca secara berkala sebelum berpergian.');
    }

    return tips;
  }
}
