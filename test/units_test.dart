import 'package:flutter_test/flutter_test.dart';
import 'package:unit_converter/units.dart';

Unit unitIn(String category, String name) => categories
    .firstWhere((c) => c.name == category)
    .units
    .firstWhere((u) => u.name == name);

void main() {
  test('length converts meters to feet', () {
    final result = convert(
      1,
      unitIn('Length', 'Meter'),
      unitIn('Length', 'Foot'),
    );
    expect(result, closeTo(3.28084, 0.00001));
  });

  test('temperature converts with offsets', () {
    final celsius = unitIn('Temperature', 'Celsius');
    final fahrenheit = unitIn('Temperature', 'Fahrenheit');
    final kelvin = unitIn('Temperature', 'Kelvin');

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

  test('formatNumber rounds to decimals and groups thousands', () {
    expect(formatNumber(3.280839895, decimals: 2), '3.28');
    expect(formatNumber(2.5, decimals: 0), '3');
    expect(formatNumber(-0.001, decimals: 2), '0');
    expect(formatNumber(1234567.891, grouping: true), '1,234,567.891');
    expect(formatNumber(-1234.5, decimals: 1, grouping: true), '-1,234.5');
    expect(formatNumber(999, grouping: true), '999');
  });

  test('Pakistani land and gold units', () {
    final kanal = unitIn('Area', 'Kanal (20 marla)');
    final marla = unitIn('Area', 'Marla (272.25 ft²)');
    final squareFoot = unitIn('Area', 'Square foot');
    expect(convert(1, kanal, marla), closeTo(20, 1e-9));
    expect(convert(1, marla, squareFoot), closeTo(272.25, 1e-9));

    final tola = unitIn('Weight', 'Tola');
    expect(convert(1, tola, unitIn('Weight', 'Masha')), closeTo(12, 1e-9));
    expect(convert(1, tola, unitIn('Weight', 'Ratti')), closeTo(96, 1e-9));
    expect(convert(1, tola, unitIn('Weight', 'Gram')), closeTo(11.664, 1e-3));
    expect(
      convert(1, unitIn('Weight', 'Seer'), unitIn('Weight', 'Chatank')),
      closeTo(16, 1e-9),
    );
  });

  test('fuel economy converts the inverse L/100 km unit', () {
    final kmPerLiter = unitIn('Fuel', 'Km/liter');
    final litersPer100 = unitIn('Fuel', 'Liter/100 km');
    expect(convert(10, kmPerLiter, litersPer100), closeTo(10, 1e-9));
    expect(convert(20, kmPerLiter, litersPer100), closeTo(5, 1e-9));
    expect(
      convert(1, unitIn('Fuel', 'Miles/gallon (US)'), kmPerLiter),
      closeTo(0.425144, 1e-6),
    );
  });

  test('unit names are unique in each category', () {
    for (final category in categories) {
      final names = category.units.map((u) => u.name).toSet();
      expect(names.length, category.units.length, reason: category.name);
    }
  });
}
