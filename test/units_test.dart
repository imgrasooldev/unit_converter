import 'package:flutter_test/flutter_test.dart';
import 'package:unit_converter/units.dart';

Unit unitNamed(String category, String name) => categories
    .firstWhere((c) => c.name == category)
    .units
    .firstWhere((u) => u.name == name);

void main() {
  test('length converts meters to feet', () {
    final result = convert(
      1,
      unitNamed('Length', 'Meter'),
      unitNamed('Length', 'Foot'),
    );
    expect(result, closeTo(3.28084, 0.00001));
  });

  test('temperature converts with offsets', () {
    final celsius = unitNamed('Temperature', 'Celsius');
    final fahrenheit = unitNamed('Temperature', 'Fahrenheit');
    final kelvin = unitNamed('Temperature', 'Kelvin');

    expect(convert(100, celsius, fahrenheit), closeTo(212, 1e-9));
    expect(convert(32, fahrenheit, celsius), closeTo(0, 1e-9));
    expect(convert(0, celsius, kelvin), closeTo(273.15, 1e-9));
    expect(convert(-40, fahrenheit, celsius), closeTo(-40, 1e-9));
  });

  test('every unit round-trips through every other unit', () {
    for (final category in categories) {
      for (final from in category.units) {
        for (final to in category.units) {
          final back = convert(convert(12.5, from, to), to, from);
          expect(back, closeTo(12.5, 1e-6), reason: '${from.name} ${to.name}');
        }
      }
    }
  });

  test('default units exist in each category', () {
    for (final category in categories) {
      expect(category.defaultFrom, lessThan(category.units.length));
      expect(category.defaultTo, lessThan(category.units.length));
      expect(category.defaultFrom, isNot(category.defaultTo));
    }
  });

  test('formatNumber trims noise and zeros', () {
    expect(formatNumber(212.00000000000003), '212');
    expect(formatNumber(0.1 + 0.2), '0.3');
    expect(formatNumber(1609.344), '1609.344');
    expect(formatNumber(-0.0), '0');
    expect(formatNumber(1e15), '1e+15');
    expect(formatNumber(double.nan), '—');
  });
}
