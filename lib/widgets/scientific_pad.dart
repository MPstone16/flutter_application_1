import 'package:material_ui/material_ui.dart';

import 'calc_button.dart';

/// Panel de funciones científicas. Es sin estado: recibe la [animation] que
/// controla su padre y la usa para que las teclas aparezcan en cascada.
class ScientificPad extends StatelessWidget {
  const ScientificPad({
    super.key,
    required this.animation,
    required this.onKeyPressed,
    required this.isRadians,
    this.columns = 4,
  });

  final Animation<double> animation;
  final ValueChanged<String> onKeyPressed;
  final bool isRadians;

  /// Teclas por fila: 4 en vertical (3 filas encima del teclado) y 2 en
  /// horizontal (6 filas al lado del teclado, alineadas con las suyas).
  final int columns;

  static const List<String> _keys = [
    'DEG', 'sin', 'cos', 'tan', //
    'ln', 'log', 'x²', 'x^y', //
    'x!', '1/x', 'π', 'e',
  ];

  bool get _isSideways => columns < 4;

  @override
  Widget build(BuildContext context) {
    final rowCount = (_keys.length / columns).ceil();
    return Padding(
      // Al lado del teclado comparte su margen inferior; encima, su margen lateral.
      padding: _isSideways
          ? const EdgeInsets.fromLTRB(10, 4, 0, 10)
          : const EdgeInsets.fromLTRB(10, 4, 10, 0),
      // AnimatedBuilder vuelve a dibujar el panel en cada fotograma de la
      // animación, sin reconstruir el resto de la pantalla.
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) => Column(
          children: [
            for (var row = 0; row < rowCount; row++)
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var col = 0; col < columns; col++)
                      Expanded(child: _animatedKey(row * columns + col)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Cada tecla empieza su animación un poco después que la anterior
  /// (efecto cascada) y aparece creciendo con un pequeño rebote.
  Widget _animatedKey(int index) {
    final start = index / _keys.length * 0.5;
    final progress = Interval(start, start + 0.5).transform(animation.value);
    final label = _keys[index];
    final text = label == 'DEG' && isRadians ? 'RAD' : label;
    return Opacity(
      opacity: progress,
      child: Transform.scale(
        scale: 0.5 + 0.5 * Curves.easeOutBack.transform(progress),
        child: CalcButton(
          label: text,
          type: ButtonType.scientific,
          fontSize: 20,
          onPressed: () => onKeyPressed(text),
        ),
      ),
    );
  }
}
