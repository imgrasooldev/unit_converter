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

  test('BMI and its category', () {
    expect(bmi(70, 170), closeTo(24.22, 0.01));
    expect(bmiCategory(17), 'Underweight');
    expect(bmiCategory(22), 'Normal');
    expect(bmiCategory(27), 'Overweight');
    expect(bmiCategory(31), 'Obese');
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
