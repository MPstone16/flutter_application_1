import 'package:material_ui/material_ui.dart';

import '../logic/calculator_engine.dart';
import '../theme/app_theme.dart';

/// Hoja inferior con el historial completo. Es sin estado: muestra la lista
/// que recibe y avisa al padre si se elige una entrada o se borra todo.
class HistorySheet extends StatelessWidget {
  const HistorySheet({
    super.key,
    required this.entries,
    required this.onSelected,
    required this.onClear,
  });

  final List<HistoryEntry> entries;
  final ValueChanged<HistoryEntry> onSelected;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final palette = context.calculatorColors;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(
              'Historial',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: palette.primaryText,
              ),
            ),
            trailing: TextButton.icon(
              onPressed: entries.isEmpty ? null : onClear,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Borrar'),
            ),
          ),
          Divider(height: 1, color: palette.divider),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                'Aún no hay operaciones',
                style: TextStyle(color: palette.secondaryText),
              ),
            )
          else
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final entry = entries[entries.length - 1 - index];
                  return ListTile(
                    title: Text(
                      entry.expression,
                      textAlign: TextAlign.right,
                      style: TextStyle(color: palette.secondaryText),
                    ),
                    subtitle: Text(
                      '= ${entry.result}',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: palette.primaryText,
                      ),
                    ),
                    onTap: () => onSelected(entry),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
