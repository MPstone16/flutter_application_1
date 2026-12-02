import 'package:material_ui/material_ui.dart';

import '../logic/calculator_engine.dart';
import '../widgets/calculator_display.dart';
import '../widgets/calculator_toolbar.dart';
import '../widgets/history_sheet.dart';
import '../widgets/keypad.dart';
import '../widgets/scientific_pad.dart';

/// Pantalla principal. Es con estado porque guarda datos que cambian:
/// la expresión y el historial (en [CalculatorEngine]), si el panel
/// científico está abierto y el controlador de su animación.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  /// El tema lo guarda el widget padre ([CalculatorApp]); aquí solo se recibe.
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

// SingleTickerProviderStateMixin da el "reloj" (vsync) que necesita el
// AnimationController para avanzar sincronizado con la pantalla.
class _CalculatorScreenState extends State<CalculatorScreen>
    with SingleTickerProviderStateMixin {
  // El estado vive aquí y se conserva entre reconstrucciones del widget.
  final CalculatorEngine _engine = CalculatorEngine();
  bool _showScientific = false;

  late final AnimationController _panelController;
  late final CurvedAnimation _panelAnimation;

  @override
  void initState() {
    super.initState();
    _panelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _panelAnimation = CurvedAnimation(
      parent: _panelController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void dispose() {
    // Los controladores de animación se liberan al cerrar la pantalla.
    _panelAnimation.dispose();
    _panelController.dispose();
    super.dispose();
  }

  void _toggleScientific() {
    setState(() => _showScientific = !_showScientific);
    if (_showScientific) {
      _panelController.forward(); // despliega el panel
    } else {
      _panelController.reverse(); // lo repliega
    }
  }

  void _onKeyPressed(String key) {
    if (key == Keypad.historyKey) {
      _openHistory();
      return;
    }
    // setState avisa a Flutter de que el estado cambió y debe volver a
    // ejecutar build() para redibujar la pantalla con los nuevos valores.
    setState(() {
      switch (key) {
        case 'C':
          _engine.clear();
        case Keypad.backspaceKey:
          _engine.backspace();
        case '=':
          _engine.evaluate();
        case '.':
          _engine.inputDecimal();
        case '(' || ')':
          _engine.inputParenthesis(key);
        case '+' || '−' || '×' || '÷':
          _engine.inputOperator(key);
        case 'x^y':
          _engine.inputOperator('^');
        case '%':
          _engine.inputPostfix('%');
        case 'x²':
          _engine.inputPostfix('²');
        case 'x!':
          _engine.inputPostfix('!');
        case '1/x':
          _engine.inputPostfix('⁻¹');
        case 'π' || 'e':
          _engine.inputConstant(key);
        case 'DEG' || 'RAD':
          _engine.toggleAngleMode();
        case '√' || 'sin' || 'cos' || 'tan' || 'ln' || 'log':
          _engine.inputFunction(key);
        default:
          _engine.inputDigit(key);
      }
    });
  }

  void _openHistory() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => HistorySheet(
        entries: _engine.history,
        onSelected: (entry) {
          setState(() => _engine.insertResult(entry.result));
          Navigator.pop(sheetContext);
        },
        onClear: () {
          setState(_engine.clearHistory);
          Navigator.pop(sheetContext);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Layout principal: barra fija arriba y dos zonas proporcionales.
        child: Column(
          children: [
            CalculatorToolbar(
              isScientific: _showScientific,
              isDarkMode: widget.isDarkMode,
              isRadians: _engine.isRadians,
              onToggleScientific: _toggleScientific,
              onToggleTheme: widget.onToggleTheme,
            ),
            Expanded(
              flex: 4,
              child: CalculatorDisplay(
                history: _engine.previousEntries,
                expression: _engine.expression,
                result: _engine.result,
                isEvaluated: _engine.isEvaluated,
              ),
            ),
            Expanded(
              flex: 5,
              // LayoutBuilder mide el alto de la zona de teclas para darle al
              // panel científico el mismo alto por fila que el teclado:
              // 3 filas del panel + 6 del teclado = 9 filas.
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final panelHeight = constraints.maxHeight * 3 / 9;
                  return Column(
                    children: [
                      // SizeTransition despliega el panel de arriba abajo
                      // haciendo crecer su alto de 0 a panelHeight.
                      SizeTransition(
                        sizeFactor: _panelAnimation,
                        alignment: Alignment.topCenter,
                        child: IgnorePointer(
                          ignoring: !_showScientific,
                          child: SizedBox(
                            height: panelHeight,
                            child: ScientificPad(
                              animation: _panelController,
                              isRadians: _engine.isRadians,
                              onKeyPressed: _onKeyPressed,
                            ),
                          ),
                        ),
                      ),
                      Expanded(child: Keypad(onKeyPressed: _onKeyPressed)),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
