import 'package:flutter_test/flutter_test.dart';
import 'package:unit_converter/expression.dart';

void main() {
  test('evaluates numbers and operator precedence', () {
    expect(evaluateExpression('12.5'), 12.5);
    expect(evaluateExpression('2+3×4'), 14);
    expect(evaluateExpression('(2+3)×4'), 20);
    expect(evaluateExpression('10÷4'), 2.5);
    expect(evaluateExpression('8−10'), -2);
    expect(evaluateExpression('−5×−2'), 10);
  });

  test('percent divides by a hundred', () {
    expect(evaluateExpression('50%'), 0.5);
    expect(evaluateExpression('200×15%'), 30);
  });

  test('forgives half-typed input', () {
    expect(evaluateExpression('2+'), 2);
    expect(evaluateExpression('(2+3'), 5);
    expect(evaluateExpression('1,500'), 1500);
  });

  test('rejects text it cannot evaluate', () {
    expect(evaluateExpression(''), isNull);
    expect(evaluateExpression('−'), isNull);
    expect(evaluateExpression('1..2'), isNull);
    expect(evaluateExpression('5÷0'), isNull);
    expect(evaluateExpression('2)'), isNull);
  });

  test('isCalculation spots operators but not a plain negative', () {
    expect(isCalculation('12'), isFalse);
    expect(isCalculation('−12'), isFalse);
    expect(isCalculation('-12'), isFalse);
    expect(isCalculation('2+2'), isTrue);
    expect(isCalculation('5−2'), isTrue);
  });
}
