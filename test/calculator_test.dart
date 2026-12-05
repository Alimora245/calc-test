import 'package:flutter_test/flutter_test.dart';

import 'package:calc_test/calculator.dart';

void main() {
  late Calculator calc;

  setUp(() => calc = Calculator());

  void press(String keys) {
    for (final k in keys.split(' ')) {
      switch (k) {
        case '.':
          calc.inputDecimal();
        case '=':
          calc.equals();
        case '+' || '−' || '×' || '÷':
          calc.setOperator(k);
        default:
          for (final d in k.split('')) {
            calc.inputDigit(d);
          }
      }
    }
  }

  test('adds two numbers', () {
    press('12 + 30 =');
    expect(calc.display, '42');
  });

  test('chains operations left to right', () {
    press('2 + 3 × 4 =');
    expect(calc.display, '20');
  });

  test('handles decimals', () {
    press('1 . 5 × 2 =');
    expect(calc.display, '3');
    calc.clear();
    press('0 . 1 + 0 . 2 =');
    expect(calc.display, '0.3');
  });

  test('division by zero shows Error', () {
    press('5 ÷ 0 =');
    expect(calc.display, 'Error');
    press('7');
    expect(calc.display, '7');
  });

  test('toggle sign, percent and backspace', () {
    press('50');
    calc.toggleSign();
    expect(calc.display, '-50');
    calc.percent();
    expect(calc.display, '-0.5');
    calc.clear();
    press('123');
    calc.backspace();
    expect(calc.display, '12');
  });
}
