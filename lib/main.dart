import 'package:material_ui/material_ui.dart';

import 'screens/calculator_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const CalculatorApp());
}

/// Raíz de la aplicación. Es con estado porque guarda el tema elegido
/// (claro u oscuro), que cambia cuando el usuario pulsa el botón de tema.
class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key});

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    // Arranca con el mismo modo que tiene configurado el teléfono.
    final brightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    _themeMode = brightness == Brightness.dark
        ? ThemeMode.dark
        : ThemeMode.light;
  }

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      // MaterialApp anima el cambio de tema mezclando ambos colores.
      themeAnimationDuration: const Duration(milliseconds: 400),
      themeAnimationCurve: Curves.easeInOut,
      home: CalculatorScreen(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
