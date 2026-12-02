import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/widgets/calc_button.dart';

void main() {
  String displayValue(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('display-value'))).data!;

  String displayExpression(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('display-expression'))).data!;

  Future<void> tapKeys(WidgetTester tester, List<String> keys) async {
    for (final key in keys) {
      await tester.tap(find.widgetWithText(CalcButton, key));
      await tester.pump();
    }
  }

  testWidgets('muestra las 20 teclas y empieza en 0', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    expect(find.byType(CalcButton), findsNWidgets(20));
    expect(displayValue(tester), '0');
  });

  testWidgets('suma desde la interfaz', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapKeys(tester, ['7', '+', '3']);
    expect(displayExpression(tester), '7 +');
    expect(displayValue(tester), '3');

    await tapKeys(tester, ['=']);
    expect(displayValue(tester), '10');
    expect(displayExpression(tester), '7 + 3 =');
  });

  testWidgets('resalta el operador elegido', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapKeys(tester, ['8', '×']);
    final button = tester.widget<CalcButton>(
      find.widgetWithText(CalcButton, '×'),
    );
    expect(button.isActive, isTrue);
  });

  testWidgets('AC limpia la pantalla', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapKeys(tester, ['9', '÷', '0', '=']);
    expect(displayValue(tester), 'Error');

    await tapKeys(tester, ['AC']);
    expect(displayValue(tester), '0');
    expect(displayExpression(tester), '');
  });

  testWidgets('se adapta a una pantalla de teléfono sin desbordes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const CalculatorApp());
    await tapKeys(tester, ['1', '2', '3', '4', '5', '6', '7', '8', '9']);

    expect(tester.takeException(), isNull);
    expect(displayValue(tester), '123456789');
  });
}
