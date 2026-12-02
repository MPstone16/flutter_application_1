import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/logic/calculator_engine.dart';

void main() {
  late CalculatorEngine engine;

  setUp(() => engine = CalculatorEngine());

  /// Pulsa teclas separadas por espacios, igual que la interfaz.
  /// Los números de varios dígitos se escriben juntos: "12.5".
  void press(String keys) {
    for (final key in keys.split(' ')) {
      switch (key) {
        case 'C':
          engine.clear();
        case '⌫':
          engine.backspace();
        case '=':
          engine.evaluate();
        case '(' || ')':
          engine.inputParenthesis(key);
        case '+' || '−' || '×' || '÷' || '^':
          engine.inputOperator(key);
        case '%' || '²' || '!' || '⁻¹':
          engine.inputPostfix(key);
        case 'π' || 'e':
          engine.inputConstant(key);
        case 'DEG':
          engine.toggleAngleMode();
        case '√' || 'sin' || 'cos' || 'tan' || 'ln' || 'log':
          engine.inputFunction(key);
        default:
          for (final char in key.split('')) {
            char == '.' ? engine.inputDecimal() : engine.inputDigit(char);
          }
      }
    }
  }

  group('operaciones básicas', () {
    test('empieza vacía', () {
      expect(engine.expression, '');
      expect(engine.result, '');
    });

    test('las cuatro operaciones', () {
      press('7 + 3 =');
      expect(engine.result, '10');
      press('9 − 12 =');
      expect(engine.result, '-3');
      press('6 × 7 =');
      expect(engine.result, '42');
      press('10 ÷ 4 =');
      expect(engine.result, '2.5');
    });

    test('respeta la prioridad de operadores', () {
      press('2 + 3 × 4 =');
      expect(engine.result, '14');
    });

    test('paréntesis', () {
      press('( 2 + 3 ) × 4 =');
      expect(engine.expression, '(2+3)×4');
      expect(engine.result, '20');
    });

    test('cierra paréntesis automáticamente al pulsar =', () {
      press('2 × ( 3 + 4 =');
      expect(engine.expression, '2×(3+4)');
      expect(engine.result, '14');
    });

    test('multiplicación implícita', () {
      press('2 ( 3 ) =');
      expect(engine.expression, '2×(3)');
      expect(engine.result, '6');
      press('C 2 π');
      expect(engine.expression, '2×π');
    });

    test('vista previa del resultado mientras se escribe', () {
      press('285 ÷ 7');
      expect(engine.isEvaluated, isFalse);
      expect(engine.result, '40.71428571');
      press('+');
      expect(engine.result, '', reason: 'termina en operador');
    });

    test('números negativos', () {
      press('− 5 + 2 =');
      expect(engine.result, '-3');
      press('C 2 × − 3 =');
      expect(engine.result, '-6');
    });

    test('cambiar de operador reemplaza el anterior', () {
      press('8 + ×');
      expect(engine.expression, '8×');
      press('2 =');
      expect(engine.result, '16');
    });

    test('un operador tras = continúa con el resultado', () {
      press('5 + 5 = × 3 =');
      expect(engine.result, '30');
    });

    test('un dígito tras = empieza una cuenta nueva', () {
      press('5 + 5 = 7');
      expect(engine.expression, '7');
      expect(engine.isEvaluated, isFalse);
    });

    test('división entre cero muestra Error y se recupera', () {
      press('5 ÷ 0 =');
      expect(engine.result, CalculatorEngine.errorText);
      expect(engine.hasError, isTrue);
      press('C 3 + 1 =');
      expect(engine.result, '4');
    });

    test('decimales y redondeo de coma flotante', () {
      press('0.1 + 0.2 =');
      expect(engine.result, '0.3');
      press('C 1..5');
      expect(engine.expression, '1.5');
      press('C .');
      expect(engine.expression, '0.');
    });

    test('porcentaje divide entre 100', () {
      press('50 % =');
      expect(engine.result, '0.5');
    });

    test('borrar el último dígito o símbolo', () {
      press('123 ⌫');
      expect(engine.expression, '12');
      press('+ ⌫ ⌫ ⌫');
      expect(engine.expression, '');
    });

    test('borrar tras = vuelve a editar la expresión', () {
      press('9 × 9 = ⌫');
      expect(engine.isEvaluated, isFalse);
      expect(engine.expression, '9×');
    });

    test('limita la cantidad de dígitos', () {
      press('1234567890123456789');
      expect(engine.expression.length, CalculatorEngine.maxDigits);
    });

    test('ignora símbolos sin sentido', () {
      press('× ) + ²');
      expect(engine.expression, '');
      press('( )');
      expect(engine.expression, '(');
    });
  });

  group('funciones científicas', () {
    test('trigonometría en grados', () {
      press('sin 30 =');
      expect(engine.expression, 'sin(30)');
      expect(engine.result, '0.5');
      press('cos 180 =');
      expect(engine.result, '-1');
      press('sin 180 =');
      expect(engine.result, '0');
      press('tan 45 =');
      expect(engine.result, '1');
    });

    test('tan(90°) no existe', () {
      press('tan 90 =');
      expect(engine.result, CalculatorEngine.errorText);
    });

    test('trigonometría en radianes', () {
      press('DEG');
      expect(engine.isRadians, isTrue);
      press('sin π =');
      expect(engine.result, '0');
      press('cos π =');
      expect(engine.result, '-1');
    });

    test('logaritmos y raíz', () {
      press('ln e =');
      expect(engine.result, '1');
      press('log 1000 =');
      expect(engine.result, '3');
      press('√ 9 =');
      expect(engine.result, '3');
      press('√ − 4 =');
      expect(engine.result, CalculatorEngine.errorText);
      press('C ln 0 =');
      expect(engine.result, CalculatorEngine.errorText);
    });

    test('potencias', () {
      press('5 ² =');
      expect(engine.result, '25');
      press('2 ^ 10 =');
      expect(engine.result, '1024');
      press('2 ^ 3 ^ 2 =');
      expect(engine.result, '512', reason: 'asociativa por la derecha');
      press('C − 2 ² =');
      expect(engine.result, '-4', reason: 'el signo va después de la potencia');
      press('10 ^ 20 =');
      expect(engine.result, '1e+20');
    });

    test('factorial', () {
      press('5 ! =');
      expect(engine.result, '120');
      press('0 ! =');
      expect(engine.result, '1');
      press('3.5 ! =');
      expect(engine.result, CalculatorEngine.errorText);
      press('C log 1000 ) ! =');
      expect(engine.result, '6', reason: 'log(1000) se redondea a 3');
    });

    test('inverso (1/x)', () {
      press('4 ⁻¹ =');
      expect(engine.result, '0.25');
      press('0 ⁻¹ =');
      expect(engine.result, CalculatorEngine.errorText);
    });

    test('constantes', () {
      press('π =');
      expect(engine.result, '3.141592654');
      press('2 e =');
      expect(engine.result, '5.436563657');
    });

    test('combinación de funciones', () {
      press('2 + √ 9 ) × 2 =');
      expect(engine.result, '8');
    });

    test('C no cambia el modo de ángulo', () {
      press('DEG C');
      expect(engine.isRadians, isTrue);
    });
  });

  group('historial', () {
    test('guarda cada operación resuelta', () {
      press('2 + 2 = 3 × 3 =');
      expect(engine.history.map((e) => '${e.expression}=${e.result}'), [
        '2+2=4',
        '3×3=9',
      ]);
    });

    test('previousEntries oculta la operación que se muestra en grande', () {
      press('2 + 2 = 3 × 3 =');
      expect(engine.previousEntries, hasLength(1));
      press('1');
      expect(engine.previousEntries, hasLength(2));
    });

    test('los errores no se guardan', () {
      press('1 ÷ 0 =');
      expect(engine.history, isEmpty);
    });

    test('insertar un resultado anterior', () {
      press('2 + 2 = C 10 +');
      engine.insertResult(engine.history.first.result);
      expect(engine.expression, '10+4');
      press('C');
      engine.insertResult('-3');
      expect(engine.expression, '(-3)');
      press('² =');
      expect(engine.result, '9');
    });

    test('C no borra el historial; clearHistory sí', () {
      press('1 + 1 = C');
      expect(engine.history, hasLength(1));
      engine.clearHistory();
      expect(engine.history, isEmpty);
    });
  });
}
