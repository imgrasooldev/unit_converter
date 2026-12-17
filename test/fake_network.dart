import 'dart:io';

/// Canned responses so tests never touch the network.
Future<Map<String, dynamic>> fakeFetcher(Uri uri) async {
  if (uri.host == 'open.er-api.com') {
    return {
      'result': 'success',
      'time_last_update_unix': 1797465600,
      'rates': {'USD': 1, 'PKR': 280, 'AED': 3.6725, 'SAR': 3.75, 'GBP': 0.79},
    };
  }
  if (uri.host == 'imgrasooldev.github.io') {
    return {'latest_build': 1, 'latest_version': '1.0.0', 'minimum_build': 0};
  }
  final hours = [for (var h = 0; h < 48; h++) h];
  String hour(int h) =>
      '2026-12-${(17 + h ~/ 24).toString().padLeft(2, '0')}T'
      '${(h % 24).toString().padLeft(2, '0')}:00';
  final days = [for (var d = 0; d < 7; d++) '2026-12-${17 + d}'];
  return {
    'current': {
      'time': '2026-12-17T13:15',
      'temperature_2m': 18.4,
      'relative_humidity_2m': 55,
      'apparent_temperature': 17.2,
      'is_day': 1,
      'weather_code': 2,
      'wind_speed_10m': 9.5,
    },
    'hourly': {
      'time': [for (final h in hours) hour(h)],
      'temperature_2m': [for (final h in hours) 10.0 + h % 12],
      'weather_code': [for (final _ in hours) 1],
      'is_day': [for (final h in hours) h % 24 >= 7 && h % 24 < 18 ? 1 : 0],
    },
    'daily': {
      'time': days,
      'weather_code': [for (final _ in days) 3],
      'temperature_2m_max': [for (var d = 0; d < 7; d++) 20.0 + d],
      'temperature_2m_min': [for (var d = 0; d < 7; d++) 8.0 + d],
      'sunrise': [for (final d in days) '${d}T06:58'],
      'sunset': [for (final d in days) '${d}T17:14'],
      'precipitation_probability_max': [for (var d = 0; d < 7; d++) d * 10],
      'uv_index_max': [for (final _ in days) 4.2],
    },
  };
}

/// Behaves like a phone with no internet.
Future<Map<String, dynamic>> failingFetcher(Uri uri) async =>
    throw const SocketException('No internet');
