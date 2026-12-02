import 'package:material_ui/material_ui.dart';

import 'calc_button.dart';

/// Teclado principal. Es sin estado: la distribución de teclas es fija y,
/// al pulsar una, solo avisa al padre mediante [onKeyPressed].
///
/// Distribución (como en el diseño de referencia):
/// ```
///  C   (   )   ×
///  √   %   ⌫   ÷
///  7   8   9   −
///  4   5   6   +
///  1   2   3  ┌─┐
///  ☰   0   .  │=│   ← "=" ocupa dos filas
/// ```
class Keypad extends StatelessWidget {
  const Keypad({super.key, required this.onKeyPressed});

  /// Identificadores de las teclas que se dibujan con icono.
  static const String backspaceKey = '⌫';
  static const String historyKey = 'Historial';

  final ValueChanged<String> onKeyPressed;

  static const List<List<String>> _topRows = [
    ['C', '(', ')', '×'],
    ['√', '%', backspaceKey, '÷'],
    ['7', '8', '9', '−'],
    ['4', '5', '6', '+'],
  ];

  static const List<List<String>> _bottomRows = [
    ['1', '2', '3'],
    [historyKey, '0', '.'],
  ];

  static ButtonType _typeFor(String label) => switch (label) {
    'C' => ButtonType.clear,
    '(' || ')' || '√' || '%' || backspaceKey => ButtonType.function,
    '×' || '÷' || '−' || '+' => ButtonType.operator,
    _ => ButtonType.number,
  };

  static IconData? _iconFor(String label) => switch (label) {
    backspaceKey => Icons.backspace_outlined,
    historyKey => Icons.format_list_bulleted,
    _ => null,
  };

  Widget _key(String label) => Expanded(
    child: CalcButton(
      label: label,
      type: _typeFor(label),
      icon: _iconFor(label),
      onPressed: () => onKeyPressed(label),
    ),
  );

  Widget _row(List<String> labels) => Expanded(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final label in labels) _key(label)],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
      // Column de filas; cada fila es un Row de teclas. Expanded reparte el
      // espacio en partes iguales, así el teclado llena cualquier pantalla.
      child: Column(
        children: [
          for (final labels in _topRows) _row(labels),
          // Las dos últimas filas ocupan el doble de alto (flex: 2): a la
          // izquierda una Column con 2 filas de 3 teclas y a la derecha "=".
          Expanded(
            flex: 2,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [for (final labels in _bottomRows) _row(labels)],
                  ),
                ),
                Expanded(
                  child: CalcButton(
                    label: '=',
                    type: ButtonType.equals,
                    fontSize: 28,
                    onPressed: () => onKeyPressed('='),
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
