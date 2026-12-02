import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Tipo de tecla: decide sus colores según el diseño.
enum ButtonType { number, function, clear, operator, equals, scientific }

/// Una tecla reutilizable. Es sin estado: todo lo que necesita (texto o
/// icono, tipo y qué hacer al pulsarla) le llega por parámetros.
class CalcButton extends StatelessWidget {
  const CalcButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = ButtonType.number,
    this.icon,
    this.fontSize = 24,
  });

  /// Texto de la tecla. Si hay [icon], se usa como descripción accesible.
  final String label;
  final VoidCallback onPressed;
  final ButtonType type;
  final IconData? icon;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final palette = context.calculatorColors;
    final colors = switch (type) {
      ButtonType.number => palette.numberKey,
      ButtonType.function => palette.functionKey,
      ButtonType.clear => palette.clearKey,
      ButtonType.operator => palette.operatorKey,
      ButtonType.equals => palette.equalsKey,
      ButtonType.scientific => palette.scientificKey,
    };
    final shape = BorderRadius.circular(10);

    return Padding(
      padding: const EdgeInsets.all(5),
      // DecoratedBox dibuja la sombra suave de las teclas del diseño.
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: shape,
          boxShadow: [
            BoxShadow(
              color: palette.keyShadow,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: colors.background,
          borderRadius: shape,
          child: InkWell(
            borderRadius: shape,
            onTap: onPressed,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(4),
                // FittedBox encoge el contenido si la tecla es muy pequeña.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: icon != null
                      ? Icon(
                          icon,
                          semanticLabel: label,
                          size: fontSize,
                          color: colors.foreground,
                        )
                      : Text(
                          label,
                          style: TextStyle(
                            fontSize: fontSize,
                            fontWeight: FontWeight.w400,
                            color: colors.foreground,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
