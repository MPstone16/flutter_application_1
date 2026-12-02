# Calculadora científica en Flutter: documentación del proyecto

Este documento explica cómo está construida la calculadora: qué widgets **con estado** (`StatefulWidget`) y **sin estado** (`StatelessWidget`) se usan, por qué se eligió cada uno, qué **layouts** organizan la pantalla y cómo funcionan las **animaciones** y el **modo oscuro**. Cada sección enlaza a la línea exacta del código.

---

## 1. Estructura del proyecto

```
lib/
├── main.dart                       → CalculatorApp       (CON ESTADO: tema claro/oscuro)
├── screens/
│   └── calculator_screen.dart      → CalculatorScreen    (CON ESTADO: expresión, panel, animación)
├── widgets/
│   ├── calculator_toolbar.dart     → CalculatorToolbar   (sin estado)
│   ├── calculator_display.dart     → CalculatorDisplay   (sin estado)
│   ├── keypad.dart                 → Keypad              (sin estado)
│   ├── scientific_pad.dart         → ScientificPad       (sin estado)
│   ├── calc_button.dart            → CalcButton          (sin estado)
│   └── history_sheet.dart          → HistorySheet        (sin estado)
├── theme/
│   └── app_theme.dart              → colores claro/oscuro del diseño
└── logic/
    └── calculator_engine.dart      → CalculatorEngine    (clase Dart pura, no es un widget)
```

Árbol de widgets en ejecución:

```
CalculatorApp (Stateful) ← guarda el tema
└── MaterialApp (theme / darkTheme / themeMode)
    └── CalculatorScreen (Stateful) ← guarda la expresión, el historial y el panel
        └── Scaffold → SafeArea → Column
            ├── CalculatorToolbar (Stateless)
            └── Expanded → Column (vertical)  o  Row (horizontal)
                ├── Expanded → CalculatorDisplay (Stateless)
                └── Expanded → LayoutBuilder → Column (vertical)  o  Row (horizontal)
                               ├── SizeTransition → ScientificPad (Stateless)
                               └── Expanded → Keypad (Stateless)
                                              └── CalcButton × 23 (Stateless)
```

La idea es que **solo dos widgets tengan estado** y los demás solo muestren datos. El estado vive en el padre y baja a los hijos como parámetros; los hijos avisan de los toques mediante funciones (*callbacks*).

---

## 2. Con estado vs. sin estado: diferencias

| | `StatelessWidget` (sin estado) | `StatefulWidget` (con estado) |
|---|---|---|
| ¿Qué es? | Un widget cuya apariencia depende **solo** de los parámetros que recibe | Un widget que guarda datos internos que **cambian con el tiempo** |
| Clases | Una sola clase con `build()` | Dos clases: el widget (inmutable) y su `State` (mutable, con `build()`) |
| ¿Cómo se actualiza? | Solo cuando su padre lo reconstruye con otros parámetros | Por sí mismo, llamando a `setState()` |
| Ciclo de vida | Solo `build()` | `initState()`, `build()`, `didUpdateWidget()`, `dispose()`… |
| Campos | Todos `final` | El widget tiene campos `final`; el `State` puede tener variables que cambian |
| Animaciones explícitas | No puede crear ni liberar un `AnimationController` | Sí: lo crea en `initState()` y lo libera en `dispose()` |

**Regla aplicada:** si un widget necesita *recordar* algo que cambia (la expresión, el tema, si el panel está abierto), es con estado. Si solo *muestra* lo que le pasan, es sin estado.

---

## 3. Widgets con estado

### 3.1 `CalculatorApp`: el tema claro/oscuro ([lib/main.dart](lib/main.dart#L12))

- **Widget:** [línea 12](lib/main.dart#L12): `class CalculatorApp extends StatefulWidget`
- **Estado:** [línea 19](lib/main.dart#L19): `_CalculatorAppState`, con la variable `_themeMode` ([línea 20](lib/main.dart#L20))
- **`initState`:** [líneas 23-31](lib/main.dart#L23-L31): arranca con el modo (claro u oscuro) que tenga el teléfono
- **Cambio de estado:** [líneas 33-39](lib/main.dart#L33-L39): `_toggleTheme()` alterna el modo dentro de `setState()`
- **Uso:** [líneas 46-51](lib/main.dart#L46-L51): `theme`, `darkTheme`, `themeMode` y la animación del cambio de tema

**¿Por qué con estado?** El modo oscuro es un dato que **cambia mientras la app está abierta** (al pulsar el botón ◐). Tiene que vivir en el widget que crea el `MaterialApp`, porque es ahí donde se elige el tema. La pantalla recibe `isDarkMode` y la función `onToggleTheme` como parámetros ([línea 52](lib/main.dart#L52)); no guarda el tema ella misma.

### 3.2 `CalculatorScreen`: la calculadora ([lib/screens/calculator_screen.dart](lib/screens/calculator_screen.dart#L13))

- **Widget:** [línea 13](lib/screens/calculator_screen.dart#L13): `class CalculatorScreen extends StatefulWidget`
- **Estado:** [líneas 30-31](lib/screens/calculator_screen.dart#L30-L31): `_CalculatorScreenState ... with SingleTickerProviderStateMixin`
- **Datos que cambian:** [líneas 33-37](lib/screens/calculator_screen.dart#L33-L37):
  - `_engine`: la expresión, el resultado y el historial;
  - `_showScientific`: si el panel científico está abierto;
  - `_panelController`: el controlador de la animación.
- **`initState`:** [líneas 40-51](lib/screens/calculator_screen.dart#L40-L51): crea el `AnimationController` y su curva
- **`dispose`:** [líneas 54-59](lib/screens/calculator_screen.dart#L54-L59): libera el controlador al cerrar la pantalla
- **`setState` al desplegar el panel:** [líneas 61-68](lib/screens/calculator_screen.dart#L61-L68)
- **`setState` al pulsar una tecla:** [líneas 70-111](lib/screens/calculator_screen.dart#L70-L111): cada tecla llama al método correspondiente de `_engine`

**¿Por qué con estado?**
1. Lo que se ve cambia con cada toque (la expresión, la vista previa, el historial). Esos datos tienen que **persistir entre reconstrucciones** y la pantalla tiene que **redibujarse** cuando cambian: eso lo dan el objeto `State` y `setState()`.
2. La animación del panel necesita un `AnimationController`, que se crea en `initState()`, se libera en `dispose()` y necesita un `vsync` (el *mixin* `SingleTickerProviderStateMixin`). Solo un `State` tiene ese ciclo de vida.

**¿Por qué no más widgets con estado?** Si cada tecla o la pantalla de resultados tuvieran su propio estado, habría que sincronizarlos entre sí. Con el estado en un solo lugar hay una única fuente de verdad, y los demás widgets son simples, reutilizables y fáciles de probar.

> **Nota:** las operaciones están en [`CalculatorEngine`](lib/logic/calculator_engine.dart#L19), una clase Dart normal (no un widget). Así la interfaz no se mezcla con los cálculos y la lógica se prueba sin abrir la app ([test/calculator_engine_test.dart](test/calculator_engine_test.dart)).

---

## 4. Widgets sin estado

| Widget | Qué hace | ¿Por qué sin estado? |
|---|---|---|
| [`CalculatorToolbar`](lib/widgets/calculator_toolbar.dart#L10) | Barra superior: botón del modo científico, indicador DEG/RAD y botón de tema | Recibe `isScientific`, `isDarkMode` e `isRadians` ([líneas 20-22](lib/widgets/calculator_toolbar.dart#L20-L22)) y avisa con *callbacks*. Sus animaciones son implícitas (sección 6.2): no necesita guardar nada |
| [`CalculatorDisplay`](lib/widgets/calculator_display.dart#L10) | Historial, expresión y resultado | Aunque el texto cambia, **este widget no lo guarda**: lo recibe del padre ([líneas 11-25](lib/widgets/calculator_display.dart#L11-L25)) y lo dibuja |
| [`Keypad`](lib/widgets/keypad.dart#L17) | Teclado principal | Las teclas son fijas ([líneas 26-36](lib/widgets/keypad.dart#L26-L36)); solo avisa al padre de cuál se pulsó |
| [`ScientificPad`](lib/widgets/scientific_pad.dart#L7) | Teclas científicas | Recibe la `animation` del padre y solo la *lee* para dibujarse. No la crea ni la libera, así que no necesita `State` |
| [`CalcButton`](lib/widgets/calc_button.dart#L10) | Una tecla | Componente reutilizable: el mismo widget dibuja las 35 teclas. Texto, icono, tipo y acción llegan por parámetros. El efecto al tocar lo gestiona `InkWell` ([línea 57](lib/widgets/calc_button.dart#L57)) internamente |
| [`HistorySheet`](lib/widgets/history_sheet.dart#L8) | Hoja inferior con el historial completo | Muestra la lista recibida y avisa si se elige una entrada o se borra todo |

---

## 5. Layouts utilizados

La app usa **layouts flexibles** (`Column`, `Row`, `Expanded`, `LayoutBuilder`) en lugar de tamaños fijos en píxeles, así que se adapta a cualquier pantalla.

### 5.1 Layout principal: se adapta a la orientación del teléfono

[lib/screens/calculator_screen.dart, líneas 132-177](lib/screens/calculator_screen.dart#L132-L177)

```
 VERTICAL (Column 4 : 5)            HORIZONTAL (Row 2 : 3)
┌────────────────────┐        ┌──────────────────────────────────┐
│ ⤢              ◐   │        │ ⤢               DEG            ◐ │
│      historial     │        │  historial   │ C  (  )  ×        │
│        285÷7       │        │              │ √  %  ⌫  ÷        │
│   = 40.71428571    │        │    285÷7     │ 7  8  9  −        │
├────────────────────┤        │ = 40.714...  │ 4  5  6  +        │
│ C  (  )  ×         │        │              │ 1  2  3  =        │
│ ...                │        │              │ ☰  0  .  =        │
└────────────────────┘        └──────────────────────────────────┘
```

- **`Scaffold`** ([línea 142](lib/screens/calculator_screen.dart#L142)): estructura base de una pantalla Material; su fondo cambia con el tema.
- **`SafeArea`** ([línea 143](lib/screens/calculator_screen.dart#L143)): evita la barra de estado, el notch y la barra de navegación (también a los lados, en horizontal).
- **`Column`** exterior ([línea 145](lib/screens/calculator_screen.dart#L145)): la barra de iconos arriba, con alto fijo, y debajo un `Expanded` con el resto de la pantalla.
- **Detección de la orientación** ([línea 133](lib/screens/calculator_screen.dart#L133)): `MediaQuery.orientationOf(context)` indica si el teléfono está en vertical u horizontal. Flutter vuelve a ejecutar `build()` cuando el usuario gira el teléfono, así que el layout cambia solo.
- **Vertical: `Column` con `flex` 4 : 5** ([líneas 166-169](lib/screens/calculator_screen.dart#L166-L169)): resultados arriba y teclado abajo, como en el diseño de referencia.
- **Horizontal: `Row` con `flex` 2 : 3** ([líneas 159-163](lib/screens/calculator_screen.dart#L159-L163)): resultados a la izquierda y teclado a la derecha.

**¿Por qué cambiar de layout en horizontal?** En horizontal el teléfono tiene poco alto (unos 360 dp). Si se mantuviera la `Column`, el teclado (6 filas) y el panel científico (3 filas más) quedarían debajo de la pantalla de resultados. Cada tecla mediría unos 20 dp, demasiado poco para pulsarla con el dedo. Al ponerlos **lado a lado** con un `Row`, el teclado aprovecha todo el alto y las teclas miden más de 40 dp. Se reutilizan los mismos widgets (`CalculatorDisplay`, `Keypad`, `ScientificPad`); solo cambia cómo se colocan.

### 5.2 Teclado: cuadrícula con una tecla de doble alto

[lib/widgets/keypad.dart, líneas 73-101](lib/widgets/keypad.dart#L73-L101)

```
Column
├── Row  [C  (  )  ×]      ← cada fila: Expanded (mismo alto)
├── Row  [√  %  ⌫  ÷]      ← cada tecla: Expanded (mismo ancho)
├── Row  [7  8  9  −]
├── Row  [4  5  6  +]
└── Expanded(flex: 2)      ← bloque de doble alto
    └── Row
        ├── Expanded(flex: 3) → Column
        │                       ├── Row [1 2 3]
        │                       └── Row [☰ 0 .]
        └── Expanded(flex: 1) → "="   ← ocupa las dos filas
```

- Las 4 primeras filas son un **`Row`** dentro de un **`Expanded`** ([método `_row`, líneas 60-66](lib/widgets/keypad.dart#L60-L66)); cada tecla va en otro `Expanded` ([método `_key`, líneas 51-58](lib/widgets/keypad.dart#L51-L58)), así todas miden lo mismo.
- **Tecla `=` de doble alto** ([líneas 78-96](lib/widgets/keypad.dart#L78-L96)): las dos últimas filas se agrupan en un `Expanded(flex: 2)`, es decir, el doble de alto que una fila. Dentro, un `Row` divide el ancho en **3 : 1**:
  - a la izquierda, una `Column` con las filas `1 2 3` y `☰ 0 .`;
  - a la derecha, el `=`, que ocupa todo el alto.

  Es la forma de que una celda abarque dos filas usando solo `Row`, `Column` y `Expanded`.
- **`CrossAxisAlignment.stretch`** ([línea 62](lib/widgets/keypad.dart#L62)) estira las teclas a todo el alto de su fila.

**¿Por qué no `GridView`?** `GridView` está pensado para listas largas con *scroll* y celdas del mismo tamaño. No permite de forma sencilla que una tecla ocupe dos filas, y el teclado debe **llenar exactamente** el espacio disponible, sin scroll.

### 5.3 Panel científico: `LayoutBuilder` + `SizeTransition`

[lib/screens/calculator_screen.dart, método `_buildKeys`, líneas 185-217](lib/screens/calculator_screen.dart#L185-L217)

| | Vertical | Horizontal |
|---|---|---|
| Dónde aparece el panel | Encima del teclado (`Column`) | A la izquierda del teclado (`Row`) |
| Forma del panel | 3 filas × 4 teclas | 6 filas × 2 teclas (alineadas con las 6 filas del teclado) |
| Tamaño que recibe | **3/9** del alto (3 filas + 6 del teclado) | **2/6** del ancho (2 columnas + 4 del teclado) |
| Dirección de la animación | De arriba abajo | De izquierda a derecha |

- **`LayoutBuilder`** ([línea 186](lib/screens/calculator_screen.dart#L186)) da el tamaño real de la zona de teclas. Con esa medida, el panel recibe la fracción justa ([líneas 204-206](lib/screens/calculator_screen.dart#L204-L206)) para que, al abrirlo, **todas las teclas midan igual** en las dos orientaciones.
- **`SizeTransition`** ([línea 198](lib/screens/calculator_screen.dart#L198)) anima el tamaño del panel de 0 a completo (sección 6.1). Su eje cambia según la orientación ([línea 200](lib/screens/calculator_screen.dart#L200)): vertical u horizontal. El `Keypad` va en un `Expanded` ([línea 188](lib/screens/calculator_screen.dart#L188)), así que se encoge solo para dejarle sitio.
- **`IgnorePointer`** ([línea 202](lib/screens/calculator_screen.dart#L202)) impide pulsar las teclas científicas mientras el panel está cerrado.
- **`ScientificPad` reutilizable:** recibe el número de columnas (`columns`, [scientific_pad.dart, línea 22](lib/widgets/scientific_pad.dart#L22)) y reparte sus 12 teclas en filas con el mismo patrón `Column` → `Row` → `Expanded` ([líneas 34-56](lib/widgets/scientific_pad.dart#L34-L56)). El mismo widget sirve para las dos orientaciones.

### 5.4 Pantalla de resultados: historial que se desplaza y texto adaptable

[lib/widgets/calculator_display.dart, líneas 34-74](lib/widgets/calculator_display.dart#L34-L74)

- **`LayoutBuilder`** ([línea 34](lib/widgets/calculator_display.dart#L34)): si hay poco alto (pantallas pequeñas o panel abierto), usa letras más pequeñas ([línea 36](lib/widgets/calculator_display.dart#L36)).
- **`Column`** ([línea 52](lib/widgets/calculator_display.dart#L52)):
  - el **historial** va en un `Expanded` ([línea 56](lib/widgets/calculator_display.dart#L56)): ocupa el espacio que sobra y se desplaza;
  - debajo, la expresión, el resultado y un `Divider` ([línea 70](lib/widgets/calculator_display.dart#L70)), como en el diseño.
- **`ListView.builder` con `reverse: true`** ([línea 111](lib/widgets/calculator_display.dart#L111)): la operación más reciente queda abajo, junto a la expresión actual.
- **`FittedBox`** ([línea 86](lib/widgets/calculator_display.dart#L86)): si una expresión larga no cabe a lo ancho, se reduce en vez de cortarse.

---

## 6. Animaciones

### 6.1 Despliegue del panel científico (animación explícita)

Una animación **explícita** la controla el programador con un `AnimationController`: decide cuándo empieza (`forward()`), cuándo se invierte (`reverse()`) y cuánto dura.

| Paso | Código |
|---|---|
| Se crea el controlador (450 ms) y una curva suave | [calculator_screen.dart, líneas 42-50](lib/screens/calculator_screen.dart#L42-L50) |
| Al pulsar ⤢ se despliega (`forward`) o se repliega (`reverse`) | [líneas 61-68](lib/screens/calculator_screen.dart#L61-L68) |
| `SizeTransition` hace crecer el panel (alto en vertical, ancho en horizontal) | [línea 198](lib/screens/calculator_screen.dart#L198) |
| `AnimatedBuilder` redibuja las teclas en cada fotograma | [scientific_pad.dart, línea 42](lib/widgets/scientific_pad.dart#L42) |
| **Cascada:** cada tecla empieza un poco después que la anterior (`Interval`) y aparece con `Opacity` + `Transform.scale` y un pequeño rebote (`easeOutBack`) | [scientific_pad.dart, líneas 64-81](lib/widgets/scientific_pad.dart#L64-L81) |
| Se libera el controlador | [calculator_screen.dart, líneas 54-59](lib/screens/calculator_screen.dart#L54-L59) |

### 6.2 Animaciones implícitas

Una animación **implícita** no necesita controlador: basta con cambiar un valor y el widget anima la transición por sí solo. Por eso los widgets que las usan pueden ser sin estado.

| Widget | Efecto | Código |
|---|---|---|
| `AnimatedSwitcher` | El icono ⤢/⤡ gira y cambia con un fundido | [calculator_toolbar.dart, línea 42](lib/widgets/calculator_toolbar.dart#L42) |
| `AnimatedOpacity` | Aparece el indicador DEG/RAD al abrir el modo científico | [calculator_toolbar.dart, línea 54](lib/widgets/calculator_toolbar.dart#L54) |
| `AnimatedRotation` | El icono ◐ gira media vuelta al cambiar de tema | [calculator_toolbar.dart, línea 71](lib/widgets/calculator_toolbar.dart#L71) |
| `AnimatedDefaultTextStyle` | Al pulsar `=` el resultado crece y la expresión se reduce | [calculator_display.dart, línea 89](lib/widgets/calculator_display.dart#L89) |
| Tema de `MaterialApp` | Los colores pasan suavemente de claro a oscuro | [main.dart, líneas 50-51](lib/main.dart#L50-L51) |

---

## 7. Modo oscuro y diseño

- **Paleta del diseño de referencia:** [lib/theme/app_theme.dart](lib/theme/app_theme.dart). Hay una versión clara ([línea 48](lib/theme/app_theme.dart#L48)) y otra oscura ([línea 62](lib/theme/app_theme.dart#L62)) con los colores de la imagen:
  - `C` turquesa;
  - `( ) √ % ⌫` turquesa claro;
  - operadores malva;
  - `=` morado oscuro;
  - números en blanco o gris.
- **`ThemeExtension`** ([línea 21](lib/theme/app_theme.dart#L21)): la paleta viaja dentro del `ThemeData` y cada widget la lee con `context.calculatorColors`. Su método `lerp` ([línea 106](lib/theme/app_theme.dart#L106)) mezcla los colores de los dos temas, y eso es lo que hace que el cambio claro → oscuro sea animado.
- **Teclas:** esquinas redondeadas y una sombra suave con `DecoratedBox` ([calc_button.dart, línea 43](lib/widgets/calc_button.dart#L43)).

---

## 8. Cómo funciona la calculadora

La lógica está en [lib/logic/calculator_engine.dart](lib/logic/calculator_engine.dart). El usuario escribe una **expresión completa**, que se guarda como una lista de símbolos. Mientras escribe, debajo aparece una **vista previa** del resultado ([`result`, línea 41](lib/logic/calculator_engine.dart#L41)). Al pulsar `=` se evalúa ([`evaluate`, línea 169](lib/logic/calculator_engine.dart#L169)) y la operación pasa al historial.

### Teclas básicas

| Tecla | Acción | Código |
|---|---|---|
| `0`–`9`, `.` | Escribe números (máx. 15 dígitos) | [`inputDigit`](lib/logic/calculator_engine.dart#L67), [`inputDecimal`](lib/logic/calculator_engine.dart#L82) |
| `+ − × ÷` | Operadores; tras `=` continúan con el resultado | [`inputOperator`](lib/logic/calculator_engine.dart#L94) |
| `( )` | Paréntesis; los que falten se cierran solos al pulsar `=` | [`inputParenthesis`](lib/logic/calculator_engine.dart#L118) |
| `√` | Raíz cuadrada | [`inputFunction`](lib/logic/calculator_engine.dart#L129) |
| `%` | Divide entre 100 | [`inputPostfix`](lib/logic/calculator_engine.dart#L143) |
| `⌫` | Borra el último símbolo | [`backspace`](lib/logic/calculator_engine.dart#L149) |
| `C` | Borra la expresión (no el historial) | [`clear`](lib/logic/calculator_engine.dart#L162) |
| `☰` | Abre el historial; tocar una entrada inserta su resultado | [`insertResult`](lib/logic/calculator_engine.dart#L190), [`_openHistory`](lib/screens/calculator_screen.dart#L113) |

### Teclas científicas (botón ⤢)

| Tecla | Acción |
|---|---|
| `DEG` / `RAD` | Cambia entre grados y radianes |
| `sin cos tan` | Trigonometría (`tan(90°)` da Error) |
| `ln log` | Logaritmo natural y decimal |
| `x²` `x^y` | Cuadrado y potencia |
| `x!` | Factorial (enteros de 0 a 170) |
| `1/x` | Inverso |
| `π e` | Constantes |

### Reglas de cálculo

- **Prioridad de operadores:** `2 + 3 × 4` da **14**. La evaluación la hace un analizador recursivo ([`_ExpressionParser`, línea 309](lib/logic/calculator_engine.dart#L309)) con un método por nivel de prioridad, de menor a mayor:
  1. `+ −` ([`_sum`](lib/logic/calculator_engine.dart#L333))
  2. `× ÷` ([`_product`](lib/logic/calculator_engine.dart#L343))
  3. signo negativo ([`_sign`](lib/logic/calculator_engine.dart#L357))
  4. `^` ([`_power`](lib/logic/calculator_engine.dart#L366))
  5. `² ! % ⁻¹` ([`_postfix`](lib/logic/calculator_engine.dart#L375))
  6. números, paréntesis y funciones ([`_primary`](lib/logic/calculator_engine.dart#L395))
- **Multiplicación implícita:** `2π` se escribe como `2×π` y `2(3)` como `2×(3)` ([`_addValue`](lib/logic/calculator_engine.dart#L244)).
- **Errores:** dividir entre cero, `√` de un negativo, `ln(0)`, etc. muestran **Error**; la siguiente tecla lo limpia.
- **Redondeo:** se muestran 10 cifras significativas, así que `0.1 + 0.2` da `0.3` y `sin(180°)` da `0`.

---

## 9. Pruebas y APK

```bash
flutter analyze          # sin problemas
flutter test             # 44 pruebas superadas
flutter build apk --release
```

- [test/calculator_engine_test.dart](test/calculator_engine_test.dart): 33 pruebas de la lógica (operaciones, prioridad, paréntesis, funciones científicas, errores, historial…).
- [test/widget_test.dart](test/widget_test.dart): 11 pruebas de la interfaz, entre ellas:
  - el `=` mide dos filas ([línea 45](test/widget_test.dart#L45));
  - el panel se despliega con animación ([línea 85](test/widget_test.dart#L85));
  - el cambio de modo oscuro ([línea 124](test/widget_test.dart#L124));
  - en horizontal, los resultados quedan al lado del teclado, las teclas miden más de 40 dp y el panel se despliega hacia un lado ([línea 158](test/widget_test.dart#L158));
  - no hay desbordes en vertical ni en horizontal ([línea 190](test/widget_test.dart#L190)).
- **APK:** `build/app/outputs/flutter-apk/app-release.apk`. Para instalarlo, cópialo al teléfono, ábrelo y permite *instalar apps de origen desconocido*; o, con el teléfono conectado por USB, ejecuta `flutter install`.
