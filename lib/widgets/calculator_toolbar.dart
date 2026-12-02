import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Barra superior: abrir/cerrar el modo científico y cambiar el tema.
///
/// Es sin estado: recibe si cada opción está activa y qué hacer al pulsar.
/// Sus animaciones son *implícitas* (AnimatedSwitcher, AnimatedRotation,
/// AnimatedOpacity): basta con cambiar el valor y el widget anima solo.
class CalculatorToolbar extends StatelessWidget {
  const CalculatorToolbar({
    super.key,
    required this.isScientific,
    required this.isDarkMode,
    required this.isRadians,
    required this.onToggleScientific,
    required this.onToggleTheme,
  });

  final bool isScientific;
  final bool isDarkMode;
  final bool isRadians;
  final VoidCallback onToggleScientific;
  final VoidCallback onToggleTheme;

  static const Duration _duration = Duration(milliseconds: 400);

  @override
  Widget build(BuildContext context) {
    final palette = context.calculatorColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      // Row: icono a la izquierda, modo de ángulo al centro y tema a la derecha.
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            key: const Key('scientific-toggle'),
            tooltip: isScientific ? 'Modo básico' : 'Modo científico',
            color: palette.primaryText,
            onPressed: onToggleScientific,
            icon: AnimatedSwitcher(
              duration: _duration,
              transitionBuilder: (child, animation) => RotationTransition(
                turns: Tween(begin: 0.5, end: 1.0).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Icon(
                isScientific ? Icons.close_fullscreen : Icons.open_in_full,
                key: ValueKey(isScientific),
              ),
            ),
          ),
          AnimatedOpacity(
            opacity: isScientific ? 1 : 0,
            duration: _duration,
            child: Text(
              isRadians ? 'RAD' : 'DEG',
              style: TextStyle(
                color: palette.secondaryText,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ),
          IconButton(
            key: const Key('theme-toggle'),
            tooltip: isDarkMode ? 'Modo claro' : 'Modo oscuro',
            color: palette.primaryText,
            onPressed: onToggleTheme,
            icon: AnimatedRotation(
              turns: isDarkMode ? 0.5 : 0,
              duration: _duration,
              curve: Curves.easeInOut,
              child: const Icon(Icons.contrast),
            ),
          ),
        ],
      ),
    );
  }
}
