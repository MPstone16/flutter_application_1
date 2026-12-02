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
  });

  final Animation<double> animation;
  final ValueChanged<String> onKeyPressed;
  final bool isRadians;

  static const List<List<String>> _rows = [
    ['DEG', 'sin', 'cos', 'tan'],
    ['ln', 'log', 'x²', 'x^y'],
    ['x!', '1/x', 'π', 'e'],
  ];

  static final int _keyCount = _rows.expand((row) => row).length;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 0),
      // AnimatedBuilder vuelve a dibujar el panel en cada fotograma de la
      // animación, sin reconstruir el resto de la pantalla.
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) => Column(
          children: [
            for (var row = 0; row < _rows.length; row++)
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var col = 0; col < _rows[row].length; col++)
                      Expanded(
                        child: _animatedKey(
                          index: row * _rows[row].length + col,
                          label: _rows[row][col],
                        ),
                      ),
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
  Widget _animatedKey({required int index, required String label}) {
    final start = index / _keyCount * 0.5;
    final progress = Interval(start, start + 0.5).transform(animation.value);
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
