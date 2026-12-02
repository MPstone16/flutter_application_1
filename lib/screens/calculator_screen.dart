import 'package:material_ui/material_ui.dart';

import '../logic/calculator_engine.dart';
import '../widgets/calculator_display.dart';
import '../widgets/keypad.dart';

/// Pantalla principal. Es con estado porque lo que muestra (el número, la
/// operación en curso) cambia cada vez que el usuario pulsa una tecla.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  // El estado vive aquí y se conserva entre reconstrucciones del widget.
  final CalculatorEngine _engine = CalculatorEngine();

  void _onKeyPressed(String key) {
    // setState avisa a Flutter de que el estado cambió y debe volver a
    // ejecutar build() para redibujar la pantalla con los nuevos valores.
    setState(() {
      switch (key) {
        case 'AC':
          _engine.clear();
        case '±':
          _engine.toggleSign();
        case '%':
          _engine.percent();
        case '⌫':
          _engine.backspace();
        case '.':
          _engine.inputDecimal();
        case '=':
          _engine.calculate();
        case '+' || '−' || '×' || '÷':
          _engine.setOperator(key);
        default:
          _engine.inputDigit(key);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Layout principal: una columna dividida en dos zonas proporcionales.
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: CalculatorDisplay(
                expression: _engine.expression,
                value: _engine.display,
              ),
            ),
            Expanded(
              flex: 5,
              child: Keypad(
                onKeyPressed: _onKeyPressed,
                activeOperator: _engine.activeOperator,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
