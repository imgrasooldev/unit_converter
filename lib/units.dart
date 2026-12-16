import 'package:material_ui/material_ui.dart';

/// A unit is converted through its category's base unit:
/// base = (value + offset) * factor.
class Unit {
  const Unit(this.name, this.symbol, this.factor, [this.offset = 0]);

  final String name;
  final String symbol;
  final double factor;
  final double offset;

  double toBase(double value) => (value + offset) * factor;

  double fromBase(double base) => base / factor - offset;
}

class Category {
  const Category(
    this.name,
    this.icon,
    this.units, {
    this.defaultFrom = 0,
    this.defaultTo = 1,
  });

  final String name;
  final IconData icon;
  final List<Unit> units;
  final int defaultFrom;
  final int defaultTo;
}

/// Converts [value] from one unit to another of the same category.
double convert(double value, Unit from, Unit to) =>
    to.fromBase(from.toBase(value));

/// Shows a number with up to 10 significant digits and no trailing zeros.
String formatNumber(double value) {
  if (value.isNaN || value.isInfinite) {
    return '—';
  }
  if (value == 0) {
    return '0';
  }
  final text = value.toStringAsPrecision(10);
  if (text.contains('e')) {
    final parts = text.split('e');
    return '${_trimZeros(parts[0])}e${parts[1]}';
  }
  return _trimZeros(text);
}

String _trimZeros(String text) =>
    text.contains('.') ? text.replaceFirst(RegExp(r'\.?0+$'), '') : text;

const categories = <Category>[
  Category('Length', Icons.straighten, defaultFrom: 2, defaultTo: 5, [
    Unit('Millimeter', 'mm', 0.001),
    Unit('Centimeter', 'cm', 0.01),
    Unit('Meter', 'm', 1),
    Unit('Kilometer', 'km', 1000),
    Unit('Inch', 'in', 0.0254),
    Unit('Foot', 'ft', 0.3048),
    Unit('Yard', 'yd', 0.9144),
    Unit('Mile', 'mi', 1609.344),
    Unit('Nautical mile', 'nmi', 1852),
  ]),
  Category('Weight', Icons.scale, defaultFrom: 1, defaultTo: 4, [
    Unit('Gram', 'g', 0.001),
    Unit('Kilogram', 'kg', 1),
    Unit('Tonne', 't', 1000),
    Unit('Ounce', 'oz', 0.028349523125),
    Unit('Pound', 'lb', 0.45359237),
    Unit('Tola', 'tola', 0.0116638038),
    Unit('Seer', 'seer', 0.93310430),
    Unit('Maund', 'maund', 37.3241720),
  ]),
  Category('Temperature', Icons.thermostat, [
    Unit('Celsius', '°C', 1),
    Unit('Fahrenheit', '°F', 5 / 9, -32),
    Unit('Kelvin', 'K', 1, -273.15),
  ]),
  Category('Area', Icons.crop_square, defaultFrom: 0, defaultTo: 2, [
    Unit('Square meter', 'm²', 1),
    Unit('Square kilometer', 'km²', 1e6),
    Unit('Square foot', 'ft²', 0.09290304),
    Unit('Square yard', 'yd²', 0.83612736),
    Unit('Square inch', 'in²', 0.00064516),
    Unit('Acre', 'ac', 4046.8564224),
    Unit('Hectare', 'ha', 10000),
    Unit('Square mile', 'mi²', 2589988.110336),
  ]),
  Category('Volume', Icons.local_drink, defaultFrom: 1, defaultTo: 3, [
    Unit('Milliliter', 'mL', 0.001),
    Unit('Liter', 'L', 1),
    Unit('Cubic meter', 'm³', 1000),
    Unit('US gallon', 'gal', 3.785411784),
    Unit('UK gallon', 'gal (UK)', 4.54609),
    Unit('US cup', 'cup', 0.2365882365),
    Unit('Tablespoon', 'tbsp', 0.01478676478125),
    Unit('Teaspoon', 'tsp', 0.00492892159375),
  ]),
  Category('Speed', Icons.speed, defaultFrom: 1, defaultTo: 2, [
    Unit('Meter/second', 'm/s', 1),
    Unit('Km/hour', 'km/h', 1 / 3.6),
    Unit('Miles/hour', 'mph', 0.44704),
    Unit('Knot', 'kn', 1852 / 3600),
  ]),
  Category('Time', Icons.schedule, defaultFrom: 2, defaultTo: 1, [
    Unit('Second', 's', 1),
    Unit('Minute', 'min', 60),
    Unit('Hour', 'h', 3600),
    Unit('Day', 'd', 86400),
    Unit('Week', 'wk', 604800),
    Unit('Year (365 days)', 'yr', 31536000),
  ]),
  Category('Data', Icons.sd_storage, defaultFrom: 4, defaultTo: 3, [
    Unit('Bit', 'b', 0.125),
    Unit('Byte', 'B', 1),
    Unit('Kilobyte (1024 B)', 'KB', 1024),
    Unit('Megabyte', 'MB', 1048576),
    Unit('Gigabyte', 'GB', 1073741824),
    Unit('Terabyte', 'TB', 1099511627776),
  ]),
  Category('Pressure', Icons.compress, defaultFrom: 3, defaultTo: 2, [
    Unit('Pascal', 'Pa', 1),
    Unit('Kilopascal', 'kPa', 1000),
    Unit('Bar', 'bar', 100000),
    Unit('PSI', 'psi', 6894.757293168),
    Unit('Atmosphere', 'atm', 101325),
  ]),
  Category('Energy', Icons.bolt, defaultFrom: 3, defaultTo: 5, [
    Unit('Joule', 'J', 1),
    Unit('Kilojoule', 'kJ', 1000),
    Unit('Calorie', 'cal', 4.184),
    Unit('Kilocalorie', 'kcal', 4184),
    Unit('Watt-hour', 'Wh', 3600),
    Unit('Kilowatt-hour', 'kWh', 3600000),
  ]),
];
