import 'package:material_ui/material_ui.dart';

/// Tipo de tecla: decide sus colores.
enum ButtonType { number, operator, function, equals }

/// Una tecla reutilizable. Es sin estado: todo lo que necesita (texto, tipo,
/// si está resaltada y qué hacer al pulsarla) le llega por parámetros.
class CalcButton extends StatelessWidget {
  const CalcButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = ButtonType.number,
    this.isActive = false,
  });

  final String label;
  final VoidCallback onPressed;
  final ButtonType type;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground) = switch (type) {
      ButtonType.number => (colors.surfaceContainerHighest, colors.onSurface),
      ButtonType.function => (
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      // Un operador elegido se muestra con los colores invertidos.
      ButtonType.operator =>
        isActive
            ? (colors.onPrimaryContainer, colors.primaryContainer)
            : (colors.primaryContainer, colors.onPrimaryContainer),
      ButtonType.equals => (colors.primary, colors.onPrimary),
    };
    final shape = BorderRadius.circular(20);

    return Padding(
      padding: const EdgeInsets.all(6),
      child: Material(
        color: background,
        borderRadius: shape,
        child: InkWell(
          borderRadius: shape,
          onTap: onPressed,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w500,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
