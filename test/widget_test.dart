import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/theme/app_theme.dart';
import 'package:flutter_application_1/widgets/calc_button.dart';
import 'package:flutter_application_1/widgets/calculator_display.dart';
import 'package:flutter_application_1/widgets/keypad.dart';
import 'package:flutter_application_1/widgets/scientific_pad.dart';

void main() {
  String textOf(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(Key(key))).data!;

  Future<void> tapKeys(WidgetTester tester, List<String> keys) async {
    for (final key in keys) {
      await tester.tap(find.widgetWithText(CalcButton, key));
      await tester.pump();
    }
  }

  /// Pantalla de teléfono vertical (360 × 780 dp).
  void usePhone(WidgetTester tester, {bool landscape = false}) {
    tester.view.physicalSize = landscape
        ? const Size(2340, 1080)
        : const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  double panelHeight(WidgetTester tester) =>
      tester.getSize(find.byType(SizeTransition)).height;

  testWidgets('muestra el teclado del diseño y empieza en 0', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const CalculatorApp());

    final keypadButtons = find.descendant(
      of: find.byType(Keypad),
      matching: find.byType(CalcButton),
    );
    expect(keypadButtons, findsNWidgets(23));
    expect(textOf(tester, 'display-expression'), '0');
  });

  testWidgets('"=" ocupa el alto de dos filas', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const CalculatorApp());

    final equals = tester.getSize(find.widgetWithText(CalcButton, '='));
    final one = tester.getSize(find.widgetWithText(CalcButton, '1'));
    expect(equals.height, closeTo(one.height * 2, 1));
    expect(equals.width, closeTo(one.width, 1));
  });

  testWidgets('escribe una expresión y la resuelve', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const CalculatorApp());

    await tapKeys(tester, ['(', '2', '+', '3', ')', '×', '4']);
    expect(textOf(tester, 'display-expression'), '(2+3)×4');
    expect(textOf(tester, 'display-result'), '= 20');

    await tapKeys(tester, ['=']);
    await tester.pumpAndSettle();
    expect(textOf(tester, 'display-result'), '= 20');

    // Tras "=" la siguiente operación deja la anterior en el historial.
    await tapKeys(tester, ['5']);
    expect(find.text('(2+3)×4'), findsOneWidget);
    expect(find.text('=20'), findsOneWidget);
  });

  testWidgets('C limpia la expresión', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const CalculatorApp());

    await tapKeys(tester, ['9', '÷', '0', '=']);
    expect(textOf(tester, 'display-result'), '= Error');

    await tapKeys(tester, ['C']);
    expect(textOf(tester, 'display-expression'), '0');
    expect(textOf(tester, 'display-result'), '');
  });

  testWidgets('el panel científico se despliega con animación', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const CalculatorApp());
    expect(panelHeight(tester), 0);

    await tester.tap(find.byKey(const Key('scientific-toggle')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final midway = panelHeight(tester);
    expect(midway, greaterThan(0), reason: 'a mitad de la animación');

    await tester.pumpAndSettle();
    expect(panelHeight(tester), greaterThan(midway));

    // Las teclas científicas quedan del mismo alto que las del teclado.
    final sin = tester.getSize(find.widgetWithText(CalcButton, 'sin'));
    final seven = tester.getSize(find.widgetWithText(CalcButton, '7'));
    expect(sin.height, closeTo(seven.height, 1));

    await tester.tap(find.byKey(const Key('scientific-toggle')));
    await tester.pumpAndSettle();
    expect(panelHeight(tester), 0);
  });

  testWidgets('usa las funciones científicas', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const CalculatorApp());
    await tester.tap(find.byKey(const Key('scientific-toggle')));
    await tester.pumpAndSettle();

    await tapKeys(tester, ['sin', '3', '0', ')', '=']);
    expect(textOf(tester, 'display-result'), '= 0.5');

    await tapKeys(tester, ['DEG']);
    expect(find.widgetWithText(ScientificPad, 'RAD'), findsOneWidget);
    await tapKeys(tester, ['cos', 'π', '=']);
    expect(textOf(tester, 'display-result'), '= -1');
  });

  testWidgets('cambia entre modo claro y oscuro', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const CalculatorApp());

    Color background() =>
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor ??
        Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor;

    expect(background(), CalculatorColors.light.background);

    await tester.tap(find.byKey(const Key('theme-toggle')));
    await tester.pumpAndSettle();
    expect(background(), CalculatorColors.dark.background);

    await tester.tap(find.byKey(const Key('theme-toggle')));
    await tester.pumpAndSettle();
    expect(background(), CalculatorColors.light.background);
  });

  testWidgets('el historial permite reutilizar un resultado', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const CalculatorApp());

    await tapKeys(tester, ['6', '×', '7', '=', 'C']);
    await tester.tap(find.bySemanticsLabel(Keypad.historyKey));
    await tester.pumpAndSettle();

    expect(find.text('= 42'), findsOneWidget);
    await tester.tap(find.text('= 42'));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'display-expression'), '42');
  });

  testWidgets('en horizontal: resultados a la izquierda y teclas cómodas', (
    tester,
  ) async {
    usePhone(tester, landscape: true);
    await tester.pumpWidget(const CalculatorApp());

    // La pantalla de resultados queda al lado del teclado, no encima.
    final display = tester.getRect(find.byType(CalculatorDisplay));
    final keypad = tester.getRect(find.byType(Keypad));
    expect(display.right, lessThanOrEqualTo(keypad.left));
    expect(display.height, closeTo(keypad.height, 1));

    // Las teclas tienen un alto usable (antes quedaban de ~20 dp).
    final seven = tester.getSize(find.widgetWithText(CalcButton, '7'));
    expect(seven.height, greaterThan(40));

    // El panel científico se despliega hacia un lado y sus teclas
    // tienen el mismo tamaño que las del teclado.
    expect(tester.getSize(find.byType(SizeTransition)).width, 0);
    await tester.tap(find.byKey(const Key('scientific-toggle')));
    await tester.pumpAndSettle();
    final sin = tester.getSize(find.widgetWithText(CalcButton, 'sin'));
    final sevenAfter = tester.getSize(find.widgetWithText(CalcButton, '7'));
    expect(sin.height, closeTo(sevenAfter.height, 1));
    expect(sin.width, closeTo(sevenAfter.width, 1));
    expect(sevenAfter.height, closeTo(seven.height, 1));

    await tapKeys(tester, ['sin', '9', '0', ')', '=']);
    expect(textOf(tester, 'display-result'), '= 1');
  });

  for (final landscape in [false, true]) {
    testWidgets(
      'sin desbordes en ${landscape ? 'horizontal' : 'vertical'} con todo abierto',
      (tester) async {
        usePhone(tester, landscape: landscape);
        await tester.pumpWidget(const CalculatorApp());
        await tester.tap(find.byKey(const Key('scientific-toggle')));
        await tester.pumpAndSettle();

        for (var i = 0; i < 6; i++) {
          await tapKeys(tester, ['1', '2', '3', '4', '+', '5', '=']);
        }
        await tapKeys(tester, ['9', '8', '7', '6', '5', '4', '3', '2', '1']);

        expect(tester.takeException(), isNull);
      },
    );
  }
}
