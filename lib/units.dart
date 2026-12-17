import 'package:material_ui/material_ui.dart';

/// A unit is converted through its category's base unit:
/// base = (value + offset) * factor.
///
/// An inverse unit (like L/100 km) is converted as base = factor / value.
class Unit {
  const Unit(this.name, this.symbol, this.factor, [this.offset = 0])
    : inverse = false;

  const Unit.inverse(this.name, this.symbol, this.factor)
    : offset = 0,
      inverse = true;

  final String name;
  final String symbol;
  final double factor;
  final double offset;
  final bool inverse;

  double toBase(double value) =>
      inverse ? factor / value : (value + offset) * factor;

  double fromBase(double base) =>
      inverse ? factor / base : base / factor - offset;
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
///
/// With [decimals], the number is rounded to that many decimal places
/// instead. With [grouping], thousands are separated by commas.
String formatNumber(double value, {int? decimals, bool grouping = false}) {
  if (value.isNaN || value.isInfinite) {
    return '—';
  }
  if (value == 0) {
    return '0';
  }
  final abs = value.abs();
  final useExponent = abs >= 1e15 || abs < 1e-9;
  String text;
  if (decimals != null && !useExponent) {
    text = _trimZeros(value.toStringAsFixed(decimals));
    if (text == '-0') {
      text = '0';
    }
  } else {
    text = value.toStringAsPrecision(10);
    if (text.contains('e')) {
      final parts = text.split('e');
      return '${_trimZeros(parts[0])}e${parts[1]}';
    }
    text = _trimZeros(text);
  }
  return grouping ? _groupThousands(text) : text;
}

String _trimZeros(String text) =>
    text.contains('.') ? text.replaceFirst(RegExp(r'\.?0+$'), '') : text;

String _groupThousands(String text) {
  final negative = text.startsWith('-');
  final body = negative ? text.substring(1) : text;
  final dot = body.indexOf('.');
  final whole = dot == -1 ? body : body.substring(0, dot);
  final fraction = dot == -1 ? '' : body.substring(dot);
  final grouped = whole.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '${negative ? '-' : ''}$grouped$fraction';
}

/// The category with the given [name], or the first one.
Category categoryNamed(String name) =>
    categories.firstWhere((c) => c.name == name, orElse: () => categories[0]);

/// The unit with the given [name] in [category], or null.
Unit? unitNamed(Category category, String name) {
  for (final unit in category.units) {
    if (unit.name == name) {
      return unit;
    }
  }
  return null;
}

const _tola = 0.0116638038;
const _seer = 0.93310430;
const _squareFoot = 0.09290304;
const _acre = 4046.8564224;

const categories = <Category>[
  Category('Length', Icons.straighten_rounded, defaultFrom: 2, defaultTo: 5, [
    Unit('Millimeter', 'mm', 0.001),
    Unit('Centimeter', 'cm', 0.01),
    Unit('Meter', 'm', 1),
    Unit('Kilometer', 'km', 1000),
    Unit('Inch', 'in', 0.0254),
    Unit('Foot', 'ft', 0.3048),
    Unit('Yard (Gaz)', 'yd', 0.9144),
    Unit('Mile', 'mi', 1609.344),
    Unit('Nautical mile', 'nmi', 1852),
    Unit('Micrometer', 'µm', 1e-6),
    Unit('Nanometer', 'nm', 1e-9),
    Unit('Light year', 'ly', 9.4607304725808e15),
  ]),
  Category('Weight', Icons.scale_rounded, defaultFrom: 1, defaultTo: 4, [
    Unit('Gram', 'g', 0.001),
    Unit('Kilogram', 'kg', 1),
    Unit('Tonne', 't', 1000),
    Unit('Ounce', 'oz', 0.028349523125),
    Unit('Pound', 'lb', 0.45359237),
    Unit('Tola', 'tola', _tola),
    Unit('Masha', 'masha', _tola / 12),
    Unit('Ratti', 'ratti', _tola / 96),
    Unit('Chatank', 'chatank', _seer / 16),
    Unit('Pao', 'pao', _seer / 4),
    Unit('Seer', 'seer', _seer),
    Unit('Maund', 'maund', 37.3241720),
    Unit('Milligram', 'mg', 1e-6),
    Unit('Carat', 'ct', 0.0002),
    Unit('Stone', 'st', 6.35029318),
  ]),
  Category('Temperature', Icons.thermostat_rounded, [
    Unit('Celsius', '°C', 1),
    Unit('Fahrenheit', '°F', 5 / 9, -32),
    Unit('Kelvin', 'K', 1, -273.15),
  ]),
  Category('Area', Icons.crop_square_rounded, defaultFrom: 9, defaultTo: 2, [
    Unit('Square meter', 'm²', 1),
    Unit('Square kilometer', 'km²', 1e6),
    Unit('Square foot', 'ft²', _squareFoot),
    Unit('Square yard', 'yd²', 0.83612736),
    Unit('Square inch', 'in²', 0.00064516),
    Unit('Acre', 'ac', _acre),
    Unit('Hectare', 'ha', 10000),
    Unit('Square mile', 'mi²', 2589988.110336),
    Unit('Marla (225 ft²)', 'marla', 225 * _squareFoot),
    Unit('Marla (272.25 ft²)', 'marla', 272.25 * _squareFoot),
    Unit('Kanal (20 marla)', 'kanal', 20 * 272.25 * _squareFoot),
    Unit('Murabba (25 acres)', 'murabba', 25 * _acre),
  ]),
  Category('Volume', Icons.local_drink_rounded, defaultFrom: 1, defaultTo: 3, [
    Unit('Milliliter', 'mL', 0.001),
    Unit('Liter', 'L', 1),
    Unit('Cubic meter', 'm³', 1000),
    Unit('US gallon', 'gal', 3.785411784),
    Unit('UK gallon', 'gal (UK)', 4.54609),
    Unit('US cup', 'cup', 0.2365882365),
    Unit('Tablespoon', 'tbsp', 0.01478676478125),
    Unit('Teaspoon', 'tsp', 0.00492892159375),
    Unit('US fluid ounce', 'fl oz', 0.0295735295625),
    Unit('US pint', 'pt', 0.473176473),
    Unit('US quart', 'qt', 0.946352946),
    Unit('Cubic foot', 'ft³', 28.316846592),
    Unit('Cubic inch', 'in³', 0.016387064),
  ]),
  Category('Speed', Icons.speed_rounded, defaultFrom: 1, defaultTo: 2, [
    Unit('Meter/second', 'm/s', 1),
    Unit('Km/hour', 'km/h', 1 / 3.6),
    Unit('Miles/hour', 'mph', 0.44704),
    Unit('Knot', 'kn', 1852 / 3600),
    Unit('Foot/second', 'ft/s', 0.3048),
    Unit('Mach', 'Mach', 343),
  ]),
  Category('Time', Icons.schedule_rounded, defaultFrom: 2, defaultTo: 1, [
    Unit('Second', 's', 1),
    Unit('Minute', 'min', 60),
    Unit('Hour', 'h', 3600),
    Unit('Day', 'd', 86400),
    Unit('Week', 'wk', 604800),
    Unit('Month (30 days)', 'mo', 2592000),
    Unit('Year (365 days)', 'yr', 31536000),
    Unit('Millisecond', 'ms', 0.001),
  ]),
  Category('Data', Icons.sd_storage_rounded, defaultFrom: 4, defaultTo: 3, [
    Unit('Bit', 'b', 0.125),
    Unit('Byte', 'B', 1),
    Unit('Kilobyte (1024 B)', 'KB', 1024),
    Unit('Megabyte', 'MB', 1048576),
    Unit('Gigabyte', 'GB', 1073741824),
    Unit('Terabyte', 'TB', 1099511627776),
    Unit('Kilobit', 'kb', 128),
    Unit('Megabit', 'Mb', 131072),
  ]),
  Category('Pressure', Icons.compress_rounded, defaultFrom: 3, defaultTo: 2, [
    Unit('Pascal', 'Pa', 1),
    Unit('Kilopascal', 'kPa', 1000),
    Unit('Bar', 'bar', 100000),
    Unit('PSI', 'psi', 6894.757293168),
    Unit('Atmosphere', 'atm', 101325),
    Unit('mmHg', 'mmHg', 133.322387415),
  ]),
  Category('Energy', Icons.bolt_rounded, defaultFrom: 3, defaultTo: 5, [
    Unit('Joule', 'J', 1),
    Unit('Kilojoule', 'kJ', 1000),
    Unit('Calorie', 'cal', 4.184),
    Unit('Kilocalorie', 'kcal', 4184),
    Unit('Watt-hour', 'Wh', 3600),
    Unit('Kilowatt-hour (unit)', 'kWh', 3600000),
    Unit('BTU', 'BTU', 1055.05585262),
  ]),
  Category('Power', Icons.electric_bolt_rounded, defaultFrom: 1, defaultTo: 2, [
    Unit('Watt', 'W', 1),
    Unit('Kilowatt', 'kW', 1000),
    Unit('Horsepower', 'hp', 745.69987158227),
    Unit('Metric horsepower', 'PS', 735.49875),
    Unit('BTU/hour', 'BTU/h', 0.29307107017),
    Unit('Ton (AC)', 'TR', 3516.85284),
  ]),
  Category('Fuel', Icons.local_gas_station_rounded, [
    Unit('Km/liter', 'km/L', 1),
    Unit.inverse('Liter/100 km', 'L/100km', 100),
    Unit('Miles/gallon (US)', 'mpg', 0.425143707),
    Unit('Miles/gallon (UK)', 'mpg (UK)', 0.354006189),
  ]),
  Category('Angle', Icons.architecture_rounded, [
    Unit('Degree', '°', 1),
    Unit('Radian', 'rad', 57.29577951308232),
    Unit('Gradian', 'grad', 0.9),
    Unit('Turn', 'turn', 360),
    Unit('Arcminute', '′', 1 / 60),
    Unit('Arcsecond', '″', 1 / 3600),
  ]),
  Category('Force', Icons.fitness_center_rounded, defaultTo: 2, [
    Unit('Newton', 'N', 1),
    Unit('Kilonewton', 'kN', 1000),
    Unit('Kilogram-force', 'kgf', 9.80665),
    Unit('Pound-force', 'lbf', 4.4482216152605),
    Unit('Dyne', 'dyn', 1e-5),
  ]),
  Category(
    'Frequency',
    Icons.graphic_eq_rounded,
    defaultFrom: 4,
    defaultTo: 0,
    [
      Unit('Hertz', 'Hz', 1),
      Unit('Kilohertz', 'kHz', 1000),
      Unit('Megahertz', 'MHz', 1e6),
      Unit('Gigahertz', 'GHz', 1e9),
      Unit('RPM', 'rpm', 1 / 60),
    ],
  ),
];
