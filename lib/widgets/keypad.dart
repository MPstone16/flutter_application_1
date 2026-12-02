import 'package:material_ui/material_ui.dart';

import 'calc_button.dart';

/// Teclado de la calculadora. Es sin estado: la distribución de teclas es
/// fija y, al pulsar una, solo avisa al padre mediante [onKeyPressed].
class Keypad extends StatelessWidget {
  const Keypad({super.key, required this.onKeyPressed, this.activeOperator});

  final ValueChanged<String> onKeyPressed;
  final String? activeOperator;

  static const List<List<String>> _rows = [
    ['AC', '±', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['⌫', '0', '.', '='],
  ];

  static ButtonType _typeFor(String label) => switch (label) {
    '÷' || '×' || '−' || '+' => ButtonType.operator,
    '=' => ButtonType.equals,
    'AC' || '±' || '%' || '⌫' => ButtonType.function,
    _ => ButtonType.number,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      // Column de 5 filas (Row) de 4 teclas. Expanded reparte el espacio en
      // partes iguales, así el teclado se adapta a cualquier tamaño de pantalla.
      child: Column(
        children: [
          for (final row in _rows)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final label in row)
                    Expanded(
                      child: CalcButton(
                        label: label,
                        type: _typeFor(label),
                        isActive: label == activeOperator,
                        onPressed: () => onKeyPressed(label),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
