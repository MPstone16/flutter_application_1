# Calculadora en Flutter: documentación del proyecto

Este documento explica cómo está construida la calculadora: qué widgets **con estado** (`StatefulWidget`) y **sin estado** (`StatelessWidget`) se usan, por qué se eligió cada uno y qué **layouts** organizan la pantalla. Cada sección enlaza a la línea exacta del código.

---

## 1. Estructura del proyecto

```
lib/
├── main.dart                      → CalculatorApp      (sin estado)
├── screens/
│   └── calculator_screen.dart     → CalculatorScreen   (CON ESTADO)
├── widgets/
│   ├── calculator_display.dart    → CalculatorDisplay  (sin estado)
│   ├── keypad.dart                → Keypad             (sin estado)
│   └── calc_button.dart           → CalcButton         (sin estado)
└── logic/
    └── calculator_engine.dart     → CalculatorEngine   (clase Dart pura, no es un widget)
```

Árbol de widgets en ejecución:

```
CalculatorApp (Stateless)
└── MaterialApp
    └── CalculatorScreen (Stateful)  ← aquí vive el estado
        └── Scaffold → SafeArea → Column
            ├── Expanded(flex: 2) → CalculatorDisplay (Stateless)
            └── Expanded(flex: 5) → Keypad (Stateless)
                                    └── Column de 5 Row
                                        └── 4 × Expanded → CalcButton (Stateless)
```

La idea es que **un solo widget tenga estado** y los demás solo muestren datos. El estado sube al padre común (`CalculatorScreen`) y baja a los hijos como parámetros; los hijos avisan de los toques mediante funciones (*callbacks*).

---

## 2. Con estado vs. sin estado: diferencias

| | `StatelessWidget` (sin estado) | `StatefulWidget` (con estado) |
|---|---|---|
| ¿Qué es? | Un widget cuya apariencia depende **solo** de los parámetros que recibe | Un widget que guarda datos internos que **cambian con el tiempo** |
| Clases | Una sola clase con `build()` | Dos clases: el widget (inmutable) y su `State` (mutable, con `build()`) |
| ¿Cómo se actualiza? | Solo cuando su padre lo reconstruye con otros parámetros | Por sí mismo, llamando a `setState()` |
| Ciclo de vida | Solo `build()` | `initState()`, `build()`, `didUpdateWidget()`, `dispose()`… |
| Campos | Todos `final` | El widget tiene campos `final`; el `State` puede tener variables que cambian |
| Coste | Más simple y ligero | Algo más de código; se usa solo donde hace falta |

**Regla aplicada:** si un widget necesita *recordar* algo que cambia (el número en pantalla, la operación pendiente), es con estado. Si solo *muestra* lo que le pasan, es sin estado.

---

## 3. El widget con estado

### `CalculatorScreen`: [lib/screens/calculator_screen.dart](lib/screens/calculator_screen.dart#L9)

- **Declaración del widget:** [línea 9](lib/screens/calculator_screen.dart#L9): `class CalculatorScreen extends StatefulWidget`
- **Creación del estado:** [línea 13](lib/screens/calculator_screen.dart#L13): `createState()` devuelve `_CalculatorScreenState`
- **Clase de estado:** [línea 16](lib/screens/calculator_screen.dart#L16): `class _CalculatorScreenState extends State<CalculatorScreen>`
- **Dato que cambia:** [línea 18](lib/screens/calculator_screen.dart#L18): `_engine`, que guarda el número en pantalla, el primer número, el operador pendiente, etc.
- **Cambio de estado con `setState`:** [líneas 20-43](lib/screens/calculator_screen.dart#L20-L43): `_onKeyPressed` modifica `_engine` dentro de `setState(() { ... })`

**¿Por qué con estado?** Cada vez que el usuario pulsa una tecla, lo que se ve cambia: el número crece, aparece la operación (`12 +`), se muestra el resultado. Esos datos tienen que **persistir entre reconstrucciones** y la pantalla tiene que **redibujarse** cuando cambian. Eso es justo lo que da un `StatefulWidget`:

1. El objeto `State` vive mientras la pantalla existe, así que `_engine` no se pierde cuando Flutter vuelve a llamar a `build()`.
2. `setState()` avisa a Flutter de que algo cambió; Flutter vuelve a ejecutar [`build()`](lib/screens/calculator_screen.dart#L45-L70) y pasa los valores nuevos a `CalculatorDisplay` y `Keypad`.

Si fuera `StatelessWidget`, no habría dónde guardar el número ni forma de pedir que la pantalla se redibuje.

**¿Por qué solo uno?** Si cada botón o la pantalla tuvieran su propio estado, habría que sincronizarlos entre sí. Con el estado en un solo lugar hay una única fuente de verdad, y los demás widgets son simples y fáciles de reutilizar y probar.

> **Nota:** las operaciones están en [`CalculatorEngine`](lib/logic/calculator_engine.dart#L9), una clase Dart normal (no un widget). Así la interfaz no se mezcla con los cálculos y la lógica se prueba sin abrir la app (ver [test/calculator_engine_test.dart](test/calculator_engine_test.dart)). `CalculatorScreen` es quien la guarda y llama a `setState` cuando la modifica.

---

## 4. Los widgets sin estado

### `CalculatorApp`: [lib/main.dart](lib/main.dart#L11)

- [Línea 11](lib/main.dart#L11): `class CalculatorApp extends StatelessWidget`
- Configura el `MaterialApp`, el tema oscuro ([líneas 19-24](lib/main.dart#L19-L24)) y la pantalla inicial ([línea 25](lib/main.dart#L25)).

**¿Por qué sin estado?** El título, el tema y la pantalla de inicio son fijos: nunca cambian mientras la app está abierta.

### `CalculatorDisplay`: [lib/widgets/calculator_display.dart](lib/widgets/calculator_display.dart#L5)

- [Línea 5](lib/widgets/calculator_display.dart#L5): `class CalculatorDisplay extends StatelessWidget`
- Recibe dos parámetros `final`: `expression` y `value` ([líneas 12-13](lib/widgets/calculator_display.dart#L12-L13)).

**¿Por qué sin estado?** Aunque el número en pantalla cambia, **este widget no lo guarda**: solo dibuja lo que recibe. Cuando el estado de `CalculatorScreen` cambia, el padre lo vuelve a crear con los textos nuevos. El dato vive en el padre; el hijo solo lo muestra.

### `Keypad`: [lib/widgets/keypad.dart](lib/widgets/keypad.dart#L7)

- [Línea 7](lib/widgets/keypad.dart#L7): `class Keypad extends StatelessWidget`
- La distribución de teclas es una constante ([líneas 13-19](lib/widgets/keypad.dart#L13-L19)).
- Al pulsar una tecla llama al *callback* del padre: [línea 47](lib/widgets/keypad.dart#L47): `onPressed: () => onKeyPressed(label)`.

**¿Por qué sin estado?** Las teclas siempre son las mismas. El teclado no decide qué pasa al pulsarlas: solo avisa al padre de *qué* tecla se pulsó. El único dato variable (`activeOperator`, el operador resaltado) también le llega como parámetro.

### `CalcButton`: [lib/widgets/calc_button.dart](lib/widgets/calc_button.dart#L8)

- [Línea 8](lib/widgets/calc_button.dart#L8): `class CalcButton extends StatelessWidget`
- Parámetros: `label`, `onPressed`, `type` e `isActive` ([líneas 17-20](lib/widgets/calc_button.dart#L17-L20)).
- Colores según el tipo de tecla ([líneas 25-37](lib/widgets/calc_button.dart#L25-L37)).

**¿Por qué sin estado?** Es un **componente reutilizable**: el mismo widget dibuja las 20 teclas. Todo lo que necesita le llega por parámetros. El efecto visual al tocar lo pone `InkWell` ([línea 46](lib/widgets/calc_button.dart#L46)), que gestiona su propia animación internamente, así que `CalcButton` no necesita estado propio.

---

## 5. Layouts utilizados

La app usa **layouts flexibles** (`Column`, `Row` y `Expanded`) en lugar de tamaños fijos en píxeles.

### 5.1 Layout principal: `Column` con `Expanded` proporcional

[lib/screens/calculator_screen.dart, líneas 47-69](lib/screens/calculator_screen.dart#L47-L69)

```dart
Scaffold(
  body: SafeArea(
    child: Column(
      children: [
        Expanded(flex: 2, child: CalculatorDisplay(...)),  // 2/7 de la altura
        Expanded(flex: 5, child: Keypad(...)),             // 5/7 de la altura
      ],
    ),
  ),
)
```

- **`Scaffold`** ([línea 47](lib/screens/calculator_screen.dart#L47)): estructura base de una pantalla Material.
- **`SafeArea`** ([línea 48](lib/screens/calculator_screen.dart#L48)): evita que el contenido quede bajo la barra de estado, el notch o la barra de navegación.
- **`Column`** ([línea 50](lib/screens/calculator_screen.dart#L50)): una calculadora se lee de arriba abajo: pantalla arriba, teclado abajo.
- **`Expanded` con `flex`** ([líneas 52-53](lib/screens/calculator_screen.dart#L52-L53) y [59-60](lib/screens/calculator_screen.dart#L59-L60)): reparte la altura en **proporción 2 : 5**, sea cual sea el tamaño del teléfono.

### 5.2 Teclado: cuadrícula hecha con `Column` + `Row` + `Expanded`

[lib/widgets/keypad.dart, líneas 34-54](lib/widgets/keypad.dart#L34-L54)

```dart
Column(                                  // 5 filas
  children: [
    for (final row in _rows)
      Expanded(                          // cada fila: misma altura
        child: Row(                      // 4 teclas por fila
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final label in row)
              Expanded(child: CalcButton(...)),  // cada tecla: mismo ancho
          ],
        ),
      ),
  ],
)
```

- **`Column`** ([línea 34](lib/widgets/keypad.dart#L34)) apila 5 filas; cada fila va en un **`Expanded`** ([línea 37](lib/widgets/keypad.dart#L37)), así todas tienen la misma altura.
- **`Row`** ([línea 38](lib/widgets/keypad.dart#L38)) pone 4 teclas en horizontal; cada una va en un **`Expanded`** ([línea 42](lib/widgets/keypad.dart#L42)), así todas tienen el mismo ancho.
- **`CrossAxisAlignment.stretch`** ([línea 39](lib/widgets/keypad.dart#L39)) estira las teclas a toda la altura de su fila.
- **`Padding`** ([línea 30](lib/widgets/keypad.dart#L30) y en cada tecla, [calc_button.dart línea 40](lib/widgets/calc_button.dart#L40)) separa las teclas entre sí.

**¿Por qué no `GridView`?** `GridView` es un widget con *scroll*, pensado para listas largas cuyas celdas suelen tener un tamaño fijo. El teclado tiene siempre 20 teclas que deben **llenar exactamente** el espacio disponible, sin scroll. Con `Column` + `Row` + `Expanded` las teclas se estiran solas para ocupar todo el espacio en cualquier pantalla.

### 5.3 Pantalla de resultados: `Column` alineada abajo a la derecha

[lib/widgets/calculator_display.dart, líneas 18-52](lib/widgets/calculator_display.dart#L18-L52)

- **`Container`** con `padding` ([línea 18](lib/widgets/calculator_display.dart#L18)) deja margen alrededor de los números.
- **`Column`** ([línea 21](lib/widgets/calculator_display.dart#L21)) con `MainAxisAlignment.end` y `CrossAxisAlignment.end` ([líneas 22-23](lib/widgets/calculator_display.dart#L22-L23)): los números quedan **abajo a la derecha**, como en una calculadora real, pegados al teclado.
- **`SizedBox`** ([línea 32](lib/widgets/calculator_display.dart#L32)) separa la operación del resultado.
- **`Flexible` + `FittedBox`** ([líneas 35-36](lib/widgets/calculator_display.dart#L35-L36)): si el número es muy largo o el teléfono está en horizontal, el texto **se reduce** para caber, en vez de cortarse o desbordar (las franjas amarillas y negras de error de Flutter).

### Justificación general del layout

1. **Adaptable:** no hay ninguna altura ni anchura fija para las zonas o las teclas, todo es proporcional. La app se ve bien en teléfonos pequeños, grandes y en horizontal (comprobado en el test [*se adapta a una pantalla de teléfono sin desbordes*](test/widget_test.dart#L61)).
2. **Refleja la forma de una calculadora:** pantalla arriba (`Column`), teclas en filas (`Row`) y columnas.
3. **Simple:** solo se usan los layouts básicos de Flutter (`Column`, `Row`, `Expanded`), sin `Stack` ni posiciones absolutas.

---

## 6. Cómo funciona la calculadora

Lógica en [lib/logic/calculator_engine.dart](lib/logic/calculator_engine.dart):

| Tecla | Acción | Código |
|---|---|---|
| `0`–`9` | Escribe un dígito (máx. 15) | [`inputDigit`](lib/logic/calculator_engine.dart#L36) |
| `.` | Punto decimal (solo uno por número) | [`inputDecimal`](lib/logic/calculator_engine.dart#L48) |
| `+ − × ÷` | Elige operación; si ya había una, la resuelve primero | [`setOperator`](lib/logic/calculator_engine.dart#L58) |
| `=` | Calcula el resultado | [`calculate`](lib/logic/calculator_engine.dart#L76) |
| `AC` | Borra todo | [`clear`](lib/logic/calculator_engine.dart#L89) |
| `±` | Cambia el signo | [`toggleSign`](lib/logic/calculator_engine.dart#L98) |
| `%` | Porcentaje (`200 + 10 %` → `20`) | [`percent`](lib/logic/calculator_engine.dart#L105) |
| `⌫` | Borra el último dígito | [`backspace`](lib/logic/calculator_engine.dart#L116) |

- Funciona como una calculadora de bolsillo: cada operación se resuelve al pulsar el siguiente operador, así que `2 + 3 × 4 =` da **20**.
- Dividir entre cero muestra **Error** ([`_compute`](lib/logic/calculator_engine.dart#L126)); la siguiente tecla numérica o `AC` lo limpia.
- Los resultados se redondean para evitar errores de coma flotante: `0.1 + 0.2` muestra `0.3` ([`_format`](lib/logic/calculator_engine.dart#L145)).
- Mientras se espera el segundo número, el operador elegido se muestra resaltado ([`activeOperator`](lib/logic/calculator_engine.dart#L27)).

---

## 7. Pruebas y APK

```bash
flutter analyze          # sin problemas
flutter test             # 21 pruebas superadas
flutter build apk --release
```

- [test/calculator_engine_test.dart](test/calculator_engine_test.dart): 16 pruebas de la lógica (operaciones, encadenado, división entre cero, decimales, porcentaje, borrado…).
- [test/widget_test.dart](test/widget_test.dart): 5 pruebas de la interfaz (teclas visibles, suma pulsando botones, operador resaltado, `AC`, pantalla de teléfono sin desbordes).
- **APK:** `build/app/outputs/flutter-apk/app-release.apk`. Para instalarlo, cópialo al teléfono, ábrelo y permite *instalar apps de origen desconocido*; o, con el teléfono conectado por USB, ejecuta `flutter install`.
