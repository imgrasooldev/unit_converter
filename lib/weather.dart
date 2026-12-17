import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'net.dart';

/// A city from the app's own list. Only its fixed coordinates are sent to
/// the weather service, never the user's location.
class City {
  const City(this.name, this.country, this.latitude, this.longitude);

  final String name;
  final String country;
  final double latitude;
  final double longitude;
}

const cities = <City>[
  City('Lahore', 'Pakistan', 31.5204, 74.3587),
  City('Karachi', 'Pakistan', 24.8607, 67.0011),
  City('Islamabad', 'Pakistan', 33.6844, 73.0479),
  City('Rawalpindi', 'Pakistan', 33.5651, 73.0169),
  City('Faisalabad', 'Pakistan', 31.4504, 73.1350),
  City('Multan', 'Pakistan', 30.1575, 71.5249),
  City('Peshawar', 'Pakistan', 34.0151, 71.5249),
  City('Quetta', 'Pakistan', 30.1798, 66.9750),
  City('Gujranwala', 'Pakistan', 32.1877, 74.1945),
  City('Sialkot', 'Pakistan', 32.4945, 74.5229),
  City('Hyderabad', 'Pakistan', 25.3960, 68.3578),
  City('Sargodha', 'Pakistan', 32.0740, 72.6861),
  City('Bahawalpur', 'Pakistan', 29.3956, 71.6836),
  City('Sukkur', 'Pakistan', 27.7052, 68.8574),
  City('Abbottabad', 'Pakistan', 34.1688, 73.2215),
  City('Mardan', 'Pakistan', 34.1986, 72.0404),
  City('Gujrat', 'Pakistan', 32.5731, 74.0789),
  City('Sahiwal', 'Pakistan', 30.6682, 73.1114),
  City('Dera Ghazi Khan', 'Pakistan', 30.0459, 70.6403),
  City('Rahim Yar Khan', 'Pakistan', 28.4202, 70.2952),
  City('Muzaffarabad', 'Pakistan', 34.3700, 73.4711),
  City('Gilgit', 'Pakistan', 35.9208, 74.3089),
  City('Skardu', 'Pakistan', 35.2971, 75.6333),
  City('Murree', 'Pakistan', 33.9070, 73.3943),
  City('Swat (Mingora)', 'Pakistan', 34.7717, 72.3600),
  City('Gwadar', 'Pakistan', 25.1264, 62.3225),
  City('Dubai', 'UAE', 25.2048, 55.2708),
  City('Abu Dhabi', 'UAE', 24.4539, 54.3773),
  City('Sharjah', 'UAE', 25.3463, 55.4209),
  City('Riyadh', 'Saudi Arabia', 24.7136, 46.6753),
  City('Jeddah', 'Saudi Arabia', 21.4858, 39.1925),
  City('Makkah', 'Saudi Arabia', 21.3891, 39.8579),
  City('Madinah', 'Saudi Arabia', 24.5247, 39.5692),
  City('Dammam', 'Saudi Arabia', 26.4207, 50.0888),
  City('Doha', 'Qatar', 25.2854, 51.5310),
  City('Kuwait City', 'Kuwait', 29.3759, 47.9774),
  City('Muscat', 'Oman', 23.5880, 58.3829),
  City('Manama', 'Bahrain', 26.2285, 50.5860),
  City('London', 'UK', 51.5074, -0.1278),
  City('Manchester', 'UK', 53.4808, -2.2426),
  City('Birmingham', 'UK', 52.4862, -1.8904),
  City('New York', 'USA', 40.7128, -74.0060),
  City('Houston', 'USA', 29.7604, -95.3698),
  City('Toronto', 'Canada', 43.6532, -79.3832),
  City('Sydney', 'Australia', -33.8688, 151.2093),
  City('Kuala Lumpur', 'Malaysia', 3.1390, 101.6869),
  City('Istanbul', 'Turkey', 41.0082, 28.9784),
  City('Beijing', 'China', 39.9042, 116.4074),
  City('Kabul', 'Afghanistan', 34.5553, 69.2075),
  City('Delhi', 'India', 28.7041, 77.1025),
];

City cityNamed(String name) =>
    cities.firstWhere((c) => c.name == name, orElse: () => cities[0]);

/// A label and icon for a WMO weather code.
({String label, IconData icon}) describeWeather(int code, {bool isDay = true}) {
  return switch (code) {
    0 => (
      label: isDay ? 'Clear sky' : 'Clear night',
      icon: isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round,
    ),
    1 || 2 => (
      label: code == 1 ? 'Mostly clear' : 'Partly cloudy',
      icon: isDay ? Icons.wb_cloudy_rounded : Icons.nights_stay_rounded,
    ),
    3 => (label: 'Cloudy', icon: Icons.cloud_rounded),
    45 || 48 => (label: 'Fog', icon: Icons.foggy),
    51 || 53 || 55 || 56 || 57 => (label: 'Drizzle', icon: Icons.grain_rounded),
    61 || 63 || 65 || 66 || 67 => (
      label: code == 65 ? 'Heavy rain' : 'Rain',
      icon: Icons.water_drop_rounded,
    ),
    71 ||
    73 ||
    75 ||
    77 ||
    85 ||
    86 => (label: 'Snow', icon: Icons.ac_unit_rounded),
    80 || 81 || 82 => (label: 'Showers', icon: Icons.umbrella_rounded),
    95 || 96 || 99 => (label: 'Thunderstorm', icon: Icons.thunderstorm_rounded),
    _ => (label: 'Cloudy', icon: Icons.cloud_rounded),
  };
}

class HourWeather {
  const HourWeather(this.time, this.temperature, this.code, this.isDay);

  final DateTime time;
  final double temperature;
  final int code;
  final bool isDay;
}

class DayWeather {
  const DayWeather({
    required this.date,
    required this.code,
    required this.min,
    required this.max,
    required this.rainChance,
    required this.sunrise,
    required this.sunset,
    required this.uvIndex,
  });

  final DateTime date;
  final int code;
  final double min;
  final double max;
  final int rainChance;
  final DateTime sunrise;
  final DateTime sunset;
  final double uvIndex;
}

/// A forecast from Open-Meteo, in the city's local time.
class WeatherReport {
  const WeatherReport({
    required this.time,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.wind,
    required this.code,
    required this.isDay,
    required this.hours,
    required this.days,
  });

  factory WeatherReport.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    final hourly = json['hourly'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;
    final now = DateTime.parse(current['time'] as String);

    List<T> list<T>(Map<String, dynamic> source, String key) =>
        (source[key] as List).cast<T>();
    double number(Object? value) => (value as num?)?.toDouble() ?? 0;

    final hourTimes = list<String>(hourly, 'time').map(DateTime.parse).toList();
    final firstHour = DateTime(now.year, now.month, now.day, now.hour);
    final hours = <HourWeather>[];
    for (var i = 0; i < hourTimes.length && hours.length < 24; i++) {
      if (!hourTimes[i].isBefore(firstHour)) {
        hours.add(
          HourWeather(
            hourTimes[i],
            number(hourly['temperature_2m'][i]),
            (hourly['weather_code'][i] as num).toInt(),
            hourly['is_day'][i] == 1,
          ),
        );
      }
    }

    final dates = list<String>(daily, 'time');
    final days = [
      for (var i = 0; i < dates.length; i++)
        DayWeather(
          date: DateTime.parse(dates[i]),
          code: (daily['weather_code'][i] as num).toInt(),
          min: number(daily['temperature_2m_min'][i]),
          max: number(daily['temperature_2m_max'][i]),
          rainChance: (daily['precipitation_probability_max'][i] as num? ?? 0)
              .toInt(),
          sunrise: DateTime.parse(daily['sunrise'][i] as String),
          sunset: DateTime.parse(daily['sunset'][i] as String),
          uvIndex: number(daily['uv_index_max'][i]),
        ),
    ];

    return WeatherReport(
      time: now,
      temperature: number(current['temperature_2m']),
      feelsLike: number(current['apparent_temperature']),
      humidity: number(current['relative_humidity_2m']).round(),
      wind: number(current['wind_speed_10m']),
      code: (current['weather_code'] as num).toInt(),
      isDay: current['is_day'] == 1,
      hours: hours,
      days: days,
    );
  }

  final DateTime time;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double wind;
  final int code;
  final bool isDay;
  final List<HourWeather> hours;
  final List<DayWeather> days;
}

Uri forecastUri(City city) => Uri.https('api.open-meteo.com', '/v1/forecast', {
  'latitude': '${city.latitude}',
  'longitude': '${city.longitude}',
  'current':
      'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,'
      'weather_code,wind_speed_10m',
  'hourly': 'temperature_2m,weather_code,is_day',
  'daily':
      'weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,'
      'precipitation_probability_max,uv_index_max',
  'timezone': 'auto',
  'forecast_days': '7',
});

/// Weather for the chosen city, kept for offline use.
class WeatherStore extends ChangeNotifier {
  WeatherStore(this._prefs, this._fetch) {
    city = cityNamed(_prefs.getString('city') ?? 'Lahore');
    _loadSaved();
  }

  final SharedPreferences _prefs;
  final JsonFetcher _fetch;

  late City city;
  WeatherReport? report;
  DateTime? updated;
  bool loading = false;
  String? error;

  bool get isStale =>
      updated == null || DateTime.now().difference(updated!).inMinutes >= 30;

  void _loadSaved() {
    report = null;
    updated = null;
    final saved = _prefs.getString('weather:${city.name}');
    if (saved == null) {
      return;
    }
    try {
      final json = jsonDecode(saved) as Map<String, dynamic>;
      report = WeatherReport.fromJson(json['data'] as Map<String, dynamic>);
      updated = DateTime.fromMillisecondsSinceEpoch(json['at'] as int);
    } catch (_) {
      report = null;
    }
  }

  Future<void> refresh({bool force = false}) async {
    if (loading || (!force && !isStale)) {
      return;
    }
    loading = true;
    error = null;
    notifyListeners();
    final requested = city;
    try {
      final json = await _fetch(forecastUri(requested));
      final fresh = WeatherReport.fromJson(json);
      if (requested != city) {
        return;
      }
      report = fresh;
      updated = DateTime.now();
      _prefs.setString(
        'weather:${requested.name}',
        jsonEncode({'data': json, 'at': updated!.millisecondsSinceEpoch}),
      );
    } catch (_) {
      error = report == null
          ? 'Couldn\'t load the weather. Check your internet and try again.'
          : 'Offline — showing saved weather.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> selectCity(City next) async {
    city = next;
    _prefs.setString('city', next.name);
    error = null;
    _loadSaved();
    notifyListeners();
    await refresh();
  }
}
