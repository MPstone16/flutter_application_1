import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/logic/calculator_engine.dart';

void main() {
  late CalculatorEngine engine;

  setUp(() => engine = CalculatorEngine());

  void press(String keys) {
    for (final key in keys.split(' ')) {
      switch (key) {
        case 'AC':
          engine.clear();
        case '±':
          engine.toggleSign();
        case '%':
          engine.percent();
        case '⌫':
          engine.backspace();
        case '=':
          engine.calculate();
        case '+' || '−' || '×' || '÷':
          engine.setOperator(key);
        default:
          for (final char in key.split('')) {
            char == '.' ? engine.inputDecimal() : engine.inputDigit(char);
          }
      }
    }
  }

  test('empieza en 0', () {
    expect(engine.display, '0');
    expect(engine.expression, '');
  });

  test('las cuatro operaciones básicas', () {
    press('7 + 3 =');
    expect(engine.display, '10');
    press('9 − 12 =');
    expect(engine.display, '-3');
    press('6 × 7 =');
    expect(engine.display, '42');
    press('10 ÷ 4 =');
    expect(engine.display, '2.5');
  });

  test('muestra la operación completa tras =', () {
    press('12 + 30 =');
    expect(engine.expression, '12 + 30 =');
  });

  test('encadena operaciones con ejecución inmediata', () {
    press('2 + 3 ×');
    expect(engine.display, '5');
    press('4 =');
    expect(engine.display, '20');
  });

  test('cambiar de operador sin escribir número no calcula', () {
    press('8 + ×');
    expect(engine.expression, '8 ×');
    press('2 =');
    expect(engine.display, '16');
  });

  test('continúa operando con el resultado anterior', () {
    press('5 + 5 = × 3 =');
    expect(engine.display, '30');
  });

  test('un dígito tras = empieza un número nuevo', () {
    press('5 + 5 = 7');
    expect(engine.display, '7');
  });

  test('división entre cero muestra Error y se recupera', () {
    press('5 ÷ 0 =');
    expect(engine.display, CalculatorEngine.errorText);
    press('+');
    expect(engine.display, CalculatorEngine.errorText);
    press('3');
    expect(engine.display, '3');
  });

  test('decimales y redondeo de coma flotante', () {
    press('0.1 + 0.2 =');
    expect(engine.display, '0.3');
    press('AC 1..5');
    expect(engine.display, '1.5');
    press('AC .');
    expect(engine.display, '0.');
  });

  test('cambio de signo', () {
    press('5 ±');
    expect(engine.display, '-5');
    press('±');
    expect(engine.display, '5');
    press('AC ±');
    expect(engine.display, '0');
  });

  test('porcentaje simple y sobre una suma', () {
    press('50 %');
    expect(engine.display, '0.5');
    press('AC 200 + 10 %');
    expect(engine.display, '20');
    press('=');
    expect(engine.display, '220');
  });

  test('borrar el último dígito', () {
    press('123 ⌫');
    expect(engine.display, '12');
    press('⌫ ⌫');
    expect(engine.display, '0');
    press('AC 5 ± ⌫');
    expect(engine.display, '0');
  });

  test('borrar no modifica un resultado', () {
    press('9 × 9 = ⌫');
    expect(engine.display, '81');
  });

  test('limita la cantidad de dígitos', () {
    press('1234567890123456789');
    expect(engine.display.length, CalculatorEngine.maxDigits);
  });

  test('operador activo solo mientras se espera el segundo número', () {
    press('4 +');
    expect(engine.activeOperator, '+');
    press('2');
    expect(engine.activeOperator, isNull);
  });

  test('AC reinicia todo', () {
    press('4 + 2 AC');
    expect(engine.display, '0');
    expect(engine.expression, '');
    expect(engine.activeOperator, isNull);
  });
}
