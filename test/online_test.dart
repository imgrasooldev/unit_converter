import 'package:flutter_test/flutter_test.dart';
import 'package:unit_converter/currency.dart';
import 'package:unit_converter/net.dart';
import 'package:unit_converter/weather.dart';

import 'fake_network.dart';

void main() {
  test('currency converts through the shared base', () {
    const rates = {'USD': 1.0, 'PKR': 280.0, 'AED': 3.6725};
    expect(convertCurrency(100, 'USD', 'PKR', rates), 28000);
    expect(convertCurrency(1, 'AED', 'PKR', rates), closeTo(76.24, 0.01));
    expect(convertCurrency(1, 'XYZ', 'PKR', rates), isNull);
  });

  test('every currency and city is listed once', () {
    expect(currencies.map((c) => c.code).toSet().length, currencies.length);
    expect(cities.map((c) => c.name).toSet().length, cities.length);
  });

  test('weather report reads the forecast from the current hour', () async {
    final json = await fakeFetcher(forecastUri(cities.first));
    final report = WeatherReport.fromJson(json);

    expect(report.temperature, 18.4);
    expect(report.hours, hasLength(24));
    expect(report.hours.first.time, DateTime(2026, 12, 17, 13));
    expect(report.days, hasLength(7));
    expect(report.days.first.sunrise, DateTime(2026, 12, 17, 6, 58));
  });

  test('weather codes have labels', () {
    expect(describeWeather(0).label, 'Clear sky');
    expect(describeWeather(0, isDay: false).label, 'Clear night');
    expect(describeWeather(63).label, 'Rain');
    expect(describeWeather(95).label, 'Thunderstorm');
  });

  test('forecast request sends only the city coordinates', () {
    final uri = forecastUri(cities.first);
    expect(uri.host, 'api.open-meteo.com');
    expect(uri.queryParameters['latitude'], '31.5204');
  });

  test('timeAgo labels', () {
    final now = DateTime(2026, 12, 17, 12);
    expect(timeAgo(now, now: now), 'just now');
    expect(timeAgo(DateTime(2026, 12, 17, 11, 30), now: now), '30 min ago');
    expect(timeAgo(DateTime(2026, 12, 17, 9), now: now), '3 h ago');
    expect(timeAgo(DateTime(2026, 12, 15, 12), now: now), '2 d ago');
  });
}
