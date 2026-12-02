import 'package:material_ui/material_ui.dart';

/// Pantalla de resultados. Es sin estado: solo dibuja los textos que recibe
/// de su padre. Cuando el padre cambia esos valores, Flutter la reconstruye.
class CalculatorDisplay extends StatelessWidget {
  const CalculatorDisplay({
    super.key,
    required this.expression,
    required this.value,
  });

  final String expression;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      // Column alineada abajo a la derecha, como en una calculadora real.
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            expression,
            key: const Key('display-expression'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 24, color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          // Flexible limita el alto disponible y FittedBox reduce el número
          // si no cabe (números largos o teléfono en horizontal).
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                key: const Key('display-value'),
                maxLines: 1,
                style: TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.w300,
                  color: colors.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
