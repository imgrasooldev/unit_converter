/// Calculations behind the everyday tools.
library;

/// [percent]% of [amount].
double percentOf(double percent, double amount) => amount * percent / 100;

/// What percent [part] is of [whole].
double percentShare(double part, double whole) => part / whole * 100;

/// Percent change from [before] to [after].
double percentChange(double before, double after) =>
    (after - before) / before.abs() * 100;

/// The price after a [percent] discount, and the amount saved.
({double finalPrice, double saved}) applyDiscount(
  double price,
  double percent,
) {
  final saved = price * percent / 100;
  return (finalPrice: price - saved, saved: saved);
}

/// Splits a bill with a tip among [people].
({double tip, double total, double perPerson}) splitBill(
  double amount,
  double tipPercent,
  int people,
) {
  final tip = amount * tipPercent / 100;
  final total = amount + tip;
  return (tip: tip, total: total, perPerson: total / people);
}

/// A span of calendar time.
typedef CalendarSpan = ({int years, int months, int days});

/// Whole years, months and days from [start] to [end] (end not before start).
CalendarSpan calendarSpan(DateTime start, DateTime end) {
  var years = end.year - start.year;
  var months = end.month - start.month;
  var days = end.day - start.day;
  if (days < 0) {
    months -= 1;
    days += DateTime(end.year, end.month, 0).day;
  }
  if (months < 0) {
    years -= 1;
    months += 12;
  }
  return (years: years, months: months, days: days);
}

/// Whole days between two dates, ignoring time of day and daylight saving.
int daysBetween(DateTime start, DateTime end) => DateTime.utc(
  end.year,
  end.month,
  end.day,
).difference(DateTime.utc(start.year, start.month, start.day)).inDays;

/// Days until the next birthday after [today] (0 if it is today).
int daysToNextBirthday(DateTime birth, DateTime today) {
  DateTime birthdayIn(int year) {
    final lastDay = DateTime(year, birth.month + 1, 0).day;
    return DateTime(
      year,
      birth.month,
      birth.day > lastDay ? lastDay : birth.day,
    );
  }

  var next = birthdayIn(today.year);
  if (daysBetween(today, next) < 0) {
    next = birthdayIn(today.year + 1);
  }
  return daysBetween(today, next);
}

/// Body mass index from weight in kg and height in cm.
double bmi(double kilograms, double centimeters) {
  final meters = centimeters / 100;
  return kilograms / (meters * meters);
}

/// The WHO category for a BMI value.
String bmiCategory(double value) {
  if (value < 18.5) {
    return 'Underweight';
  }
  if (value < 25) {
    return 'Normal';
  }
  if (value < 30) {
    return 'Overweight';
  }
  return 'Obese';
}

/// The bases offered by the number base tool.
const numberBases = {'Decimal': 10, 'Binary': 2, 'Octal': 8, 'Hex': 16};

/// [text] written in [fromBase] converted to every base, or null if invalid.
Map<String, String>? convertNumberBase(String text, int fromBase) {
  final clean = text.trim().toLowerCase();
  if (clean.isEmpty) {
    return null;
  }
  final value = BigInt.tryParse(clean, radix: fromBase);
  if (value == null) {
    return null;
  }
  return {
    for (final entry in numberBases.entries)
      entry.key: value.toRadixString(entry.value).toUpperCase(),
  };
}
