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

/// Gold karats and their purity out of 24.
const goldKarats = [24, 22, 21, 18];

/// Price of gold weighing [tola] at [karat], given the 24K rate per tola.
double goldPrice(double tola, int karat, double ratePerTola24k) =>
    tola * ratePerTola24k * karat / 24;

/// Grams in one tola.
const gramsPerTola = 11.6638038;

/// A plot of [lengthFeet] × [widthFeet] in local land units.
({
  double squareFeet,
  double squareYards,
  double marla,
  double kanal,
  double marla225,
})
landArea(double lengthFeet, double widthFeet) {
  final squareFeet = lengthFeet * widthFeet;
  return (
    squareFeet: squareFeet,
    squareYards: squareFeet / 9,
    marla: squareFeet / 272.25,
    kanal: squareFeet / 272.25 / 20,
    marla225: squareFeet / 225,
  );
}

/// Silver nisab in tola.
const silverNisabTola = 52.5;

/// Zakat at 2.5% on [assets] minus [debts]. With a silver rate per tola,
/// also says whether the net amount reaches the silver nisab.
({double net, double zakat, double? nisab, bool due}) zakatDue(
  double assets,
  double debts, {
  double? silverRatePerTola,
}) {
  final net = assets - debts;
  final nisab = silverRatePerTola == null
      ? null
      : silverRatePerTola * silverNisabTola;
  final due = net > 0 && (nisab == null || net >= nisab);
  return (net: net, zakat: due ? net * 0.025 : 0, nisab: nisab, due: due);
}

/// Fuel needed and its cost for a trip.
({double liters, double cost}) fuelCost(
  double distanceKm,
  double kmPerLiter,
  double pricePerLiter, {
  bool roundTrip = false,
}) {
  final liters = distanceKm * (roundTrip ? 2 : 1) / kmPerLiter;
  return (liters: liters, cost: liters * pricePerLiter);
}

/// Monthly installment for a loan at [annualRatePercent] over [months].
({double installment, double total, double interest}) loanInstallment(
  double principal,
  double annualRatePercent,
  int months,
) {
  final rate = annualRatePercent / 12 / 100;
  final installment = rate == 0
      ? principal / months
      : principal *
            rate *
            _power(1 + rate, months) /
            (_power(1 + rate, months) - 1);
  final total = installment * months;
  return (installment: installment, total: total, interest: total - principal);
}

double _power(double base, int exponent) {
  var result = 1.0;
  for (var i = 0; i < exponent; i++) {
    result *= base;
  }
  return result;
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
