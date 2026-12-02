import 'dart:convert';

import 'package:http/http.dart' as http;

import 'weather_model.dart';

/// Truyền khoá API khi chạy: flutter run --dart-define=OWM_API_KEY=xxxx
const String kApiKey = String.fromEnvironment('OWM_API_KEY');
const String _base = 'https://api.openweathermap.org/data/2.5/weather';

class NetworkHelper {
  Future<WeatherModel> _get(Map<String, String> query) async {
    final uri = Uri.parse(
      _base,
    ).replace(queryParameters: {...query, 'appid': kApiKey, 'units': 'metric'});
    final response = await http.get(uri);
    if (response.statusCode == 404) {
      throw Exception('Không tìm thấy thành phố');
    }
    if (response.statusCode != 200) {
      throw Exception('Lỗi máy chủ (${response.statusCode})');
    }
    return WeatherModel.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<WeatherModel> byCity(String city) async {
    if (kApiKey.isNotEmpty) return _get({'q': city});
    final data = await _openMeteoJson(
      Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
        'name': city,
        'count': '1',
      }),
    );
    final results = data['results'] as List?;
    if (results == null || results.isEmpty) {
      throw Exception('Không tìm thấy thành phố');
    }
    final place = results.first as Map<String, dynamic>;
    return _forecast(
      place['latitude'] as num,
      place['longitude'] as num,
      place['name'] as String,
      place['country_code'] as String? ?? '',
    );
  }

  Future<WeatherModel> byCoordinates(double lat, double lon) {
    if (kApiKey.isNotEmpty) return _get({'lat': '$lat', 'lon': '$lon'});
    return _forecast(lat, lon, 'Current location', '');
  }

  Future<Map<String, dynamic>> _openMeteoJson(Uri uri) async {
    final response = await http.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw Exception('Lỗi máy chủ (${response.statusCode})');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<WeatherModel> _forecast(
    num lat,
    num lon,
    String city,
    String country,
  ) async {
    final data = await _openMeteoJson(
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': '$lat',
        'longitude': '$lon',
        'current': 'temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code',
        'daily': 'temperature_2m_min,temperature_2m_max',
        'forecast_days': '1',
        'wind_speed_unit': 'ms',
        'timezone': 'auto',
      }),
    );
    final current = data['current'] as Map<String, dynamic>;
    final daily = data['daily'] as Map<String, dynamic>;
    final (conditionId, description) = switch (current['weather_code']) {
      0 => (800, 'Clear sky'),
      1 => (801, 'Mainly clear'),
      2 => (802, 'Partly cloudy'),
      3 => (804, 'Overcast'),
      45 || 48 => (701, 'Fog'),
      51 || 53 || 55 || 56 || 57 => (300, 'Drizzle'),
      61 || 63 || 65 || 66 || 67 || 80 || 81 || 82 => (500, 'Rain'),
      71 || 73 || 75 || 77 || 85 || 86 => (600, 'Snow'),
      95 || 96 || 99 => (200, 'Thunderstorm'),
      _ => (804, 'Unknown conditions'),
    };
    return WeatherModel(
      city: city,
      country: country,
      temperature: (current['temperature_2m'] as num).round(),
      feelsLike: (current['apparent_temperature'] as num).round(),
      tempMin: ((daily['temperature_2m_min'] as List).first as num).round(),
      tempMax: ((daily['temperature_2m_max'] as List).first as num).round(),
      humidity: (current['relative_humidity_2m'] as num).round(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      description: description,
      conditionId: conditionId,
      timezoneOffset: (data['utc_offset_seconds'] as num).toInt(),
    );
  }
}
