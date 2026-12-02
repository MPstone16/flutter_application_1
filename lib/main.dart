import 'package:material_ui/material_ui.dart';

import 'screens/calculator_screen.dart';

void main() {
  runApp(const CalculatorApp());
}

/// Raíz de la aplicación. Es sin estado: solo configura el tema y la
/// pantalla inicial, y nada de eso cambia mientras la app está abierta.
class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      home: const CalculatorScreen(),
    );
  }
}
