import 'package:material_ui/material_ui.dart';

import '../logic/calculator_engine.dart';
import '../theme/app_theme.dart';

/// Pantalla de resultados: historial, expresión y resultado.
///
/// Es sin estado: solo dibuja los datos que recibe de su padre. Cuando el
/// padre cambia esos valores, Flutter la reconstruye.
class CalculatorDisplay extends StatelessWidget {
  const CalculatorDisplay({
    super.key,
    required this.history,
    required this.expression,
    required this.result,
    required this.isEvaluated,
  });

  final List<HistoryEntry> history;
  final String expression;
  final String result;

  /// Tras `=` el resultado pasa a ser el texto grande y la expresión se
  /// reduce; mientras se escribe es al revés.
  final bool isEvaluated;

  static const Duration _duration = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context) {
    final palette = context.calculatorColors;
    // LayoutBuilder da el alto disponible: con poco espacio (teléfono en
    // horizontal o panel científico abierto) se usan letras más pequeñas.
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 170;
        // Se parte del estilo del tema para conservar su fuente:
        // AnimatedDefaultTextStyle reemplaza el estilo completo.
        final base = Theme.of(context).textTheme.bodyLarge!;
        final bigStyle = base.copyWith(
          fontSize: compact ? 30 : 44,
          fontWeight: FontWeight.w700,
          color: palette.primaryText,
        );
        final smallStyle = base.copyWith(
          fontSize: compact ? 18 : 26,
          fontWeight: FontWeight.w500,
          color: palette.primaryText.withValues(alpha: 0.75),
        );
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // El historial ocupa todo el espacio que sobra y se desplaza.
              Expanded(child: _HistoryList(entries: history)),
              _line(
                key: const Key('display-expression'),
                text: expression.isEmpty ? '0' : expression,
                style: isEvaluated ? smallStyle : bigStyle,
              ),
              _line(
                key: const Key('display-result'),
                text: result.isEmpty ? '' : '= $result',
                style: isEvaluated
                    ? bigStyle
                    : smallStyle.copyWith(color: palette.secondaryText),
              ),
              const SizedBox(height: 8),
              Divider(height: 1, thickness: 1, color: palette.divider),
            ],
          ),
        );
      },
    );
  }

  /// Una línea alineada a la derecha. AnimatedDefaultTextStyle anima el
  /// cambio de tamaño y color al pulsar `=`; FittedBox encoge el texto si
  /// no cabe a lo ancho.
  Widget _line({
    required Key key,
    required String text,
    required TextStyle style,
  }) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: AnimatedDefaultTextStyle(
        duration: _duration,
        curve: Curves.easeOut,
        style: style,
        child: Text(text, key: key, maxLines: 1),
      ),
    );
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({required this.entries});

  final List<HistoryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 15,
      color: context.calculatorColors.secondaryText,
    );
    // reverse: la operación más reciente queda abajo, junto a la expresión.
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[entries.length - 1 - index];
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(entry.expression, style: style, textAlign: TextAlign.right),
              Text('=${entry.result}', style: style),
            ],
          ),
        );
      },
    );
  }
}
