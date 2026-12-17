import 'package:flutter_test/flutter_test.dart';
import 'package:unit_converter/tools.dart';

void main() {
  test('percentages', () {
    expect(percentOf(15, 2000), 300);
    expect(percentShare(50, 200), 25);
    expect(percentChange(80, 100), 25);
    expect(percentChange(100, 80), -20);
  });

  test('discount', () {
    final result = applyDiscount(2500, 20);
    expect(result.finalPrice, 2000);
    expect(result.saved, 500);
  });

  test('bill split with tip', () {
    final result = splitBill(4800, 10, 4);
    expect(result.tip, 480);
    expect(result.total, 5280);
    expect(result.perPerson, 1320);
  });

  test('calendar span borrows days and months', () {
    expect(calendarSpan(DateTime(2000, 1, 31), DateTime(2026, 12, 17)), (
      years: 26,
      months: 10,
      days: 16,
    ));
    expect(calendarSpan(DateTime(2024, 3, 15), DateTime(2024, 3, 15)), (
      years: 0,
      months: 0,
      days: 0,
    ));
    expect(calendarSpan(DateTime(2023, 12, 20), DateTime(2024, 1, 5)), (
      years: 0,
      months: 0,
      days: 16,
    ));
  });

  test('days between and next birthday', () {
    expect(daysBetween(DateTime(2026, 1, 1), DateTime(2027, 1, 1)), 365);
    expect(
      daysToNextBirthday(DateTime(2000, 12, 18), DateTime(2026, 12, 17)),
      1,
    );
    expect(
      daysToNextBirthday(DateTime(2000, 12, 17), DateTime(2026, 12, 17)),
      0,
    );
    expect(
      daysToNextBirthday(DateTime(2000, 2, 29), DateTime(2026, 3, 1)),
      364,
    );
  });

  test('gold price by karat', () {
    expect(goldPrice(1, 24, 300000), 300000);
    expect(goldPrice(2, 22, 240000), 440000);
    expect(goldPrice(0.5, 21, 240000), 105000);
  });

  test('land area in local units', () {
    final area = landArea(45, 30.25);
    expect(area.squareFeet, closeTo(1361.25, 1e-9));
    expect(area.marla, closeTo(5, 1e-9));
    expect(area.kanal, closeTo(0.25, 1e-9));
    expect(area.squareYards, closeTo(151.25, 1e-9));
  });

  test('zakat respects debts and nisab', () {
    final plain = zakatDue(500000, 100000);
    expect(plain.net, 400000);
    expect(plain.zakat, 10000);
    expect(plain.due, isTrue);

    final small = zakatDue(100000, 0, silverRatePerTola: 3000);
    expect(small.nisab, 157500);
    expect(small.due, isFalse);
    expect(small.zakat, 0);
  });

  test('fuel cost for one way and round trip', () {
    final oneWay = fuelCost(380, 14, 270);
    expect(oneWay.liters, closeTo(27.142857, 1e-5));
    expect(oneWay.cost, closeTo(7328.571428, 1e-5));
    expect(fuelCost(100, 10, 250, roundTrip: true).cost, 5000);
  });

  test('loan installment with and without markup', () {
    final loan = loanInstallment(1000000, 18, 36);
    expect(loan.installment, closeTo(36152.39, 0.01));
    expect(loan.interest, closeTo(loan.total - 1000000, 1e-6));
    expect(loanInstallment(120000, 0, 12).installment, 10000);
  });

  test('number bases', () {
    expect(convertNumberBase('255', 10), {
      'Decimal': '255',
      'Binary': '11111111',
      'Octal': '377',
      'Hex': 'FF',
    });
    expect(convertNumberBase('ff', 16)!['Decimal'], '255');
    expect(convertNumberBase('102', 2), isNull);
    expect(convertNumberBase('', 10), isNull);
  });
}
