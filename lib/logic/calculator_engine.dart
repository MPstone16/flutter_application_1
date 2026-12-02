import 'dart:math' as math;

/// Una operación ya resuelta, para el historial.
class HistoryEntry {
  const HistoryEntry(this.expression, this.result);

  final String expression;
  final String result;
}

/// Lógica pura de la calculadora (sin Flutter).
///
/// Separarla de la interfaz permite probarla con tests unitarios y deja a
/// los widgets solo la tarea de mostrar el estado y avisar de los toques.
///
/// El usuario escribe una expresión completa (`2 + 3 × (4 − 1)`) que se
/// guarda como una lista de símbolos (*tokens*). Al pulsar `=` se evalúa
/// respetando la prioridad de operadores: `2 + 3 × 4` da 14.
class CalculatorEngine {
  static const int maxDigits = 15;
  static const int maxHistory = 50;
  static const String errorText = 'Error';

  static const Set<String> binaryOperators = {'+', '−', '×', '÷', '^'};
  static const Set<String> functions = {'sin', 'cos', 'tan', 'ln', 'log', '√'};
  static const Set<String> postfixOperators = {'²', '!', '%', '⁻¹'};
  static const Set<String> constants = {'π', 'e'};

  final List<String> _tokens = [];
  final List<HistoryEntry> _history = [];
  String _result = '';
  bool _isEvaluated = false;
  bool _hasError = false;
  bool _isRadians = false;

  /// Expresión que se está escribiendo (o la última evaluada).
  String get expression => _tokens.join();

  /// Tras `=`, el resultado final. Mientras se escribe, una vista previa
  /// del resultado (vacía si la expresión aún no es válida).
  String get result {
    if (_hasError) return errorText;
    if (_isEvaluated) return _result;
    return _preview();
  }

  /// `true` justo después de pulsar `=` con éxito.
  bool get isEvaluated => _isEvaluated;

  bool get hasError => _hasError;

  /// `true` si los ángulos se interpretan en radianes; `false`, en grados.
  bool get isRadians => _isRadians;

  /// Todas las operaciones resueltas, de la más antigua a la más reciente.
  List<HistoryEntry> get history => List.unmodifiable(_history);

  /// Historial sin la operación que se está mostrando en grande.
  List<HistoryEntry> get previousEntries => List.unmodifiable(
    _isEvaluated ? _history.sublist(0, _history.length - 1) : _history,
  );

  // ---------------------------------------------------------------------
  // Entrada
  // ---------------------------------------------------------------------

  void inputDigit(String digit) {
    _hasError = false;
    _startNewIfEvaluated();
    final last = _last;
    if (last != null && _isEditableNumber(last)) {
      if (last == '0') {
        _tokens.last = digit;
      } else if (last.replaceAll('.', '').length < maxDigits) {
        _tokens.last = last + digit;
      }
      return;
    }
    _addValue(digit);
  }

  void inputDecimal() {
    _hasError = false;
    _startNewIfEvaluated();
    final last = _last;
    if (last != null && _isEditableNumber(last)) {
      if (!last.contains('.')) _tokens.last = '$last.';
      return;
    }
    _addValue('0.');
  }

  /// `+`, `−`, `×`, `÷` o `^`. Tras `=`, continúa operando con el resultado.
  void inputOperator(String operator) {
    _hasError = false;
    _continueFromResult();
    var last = _last;
    if (last != null && binaryOperators.contains(last)) {
      // Permite un negativo después de × ÷ ^ (2 × −3)...
      if (operator == '−' && last != '−' && last != '+') {
        _tokens.add(operator);
        return;
      }
      // ...y si no, el operador nuevo reemplaza al anterior.
      while (_last != null && binaryOperators.contains(_last)) {
        _tokens.removeLast();
      }
      last = _last;
    }
    if (last == null || last == '(' || _isFunction(last)) {
      // Al inicio o tras un paréntesis solo tiene sentido el signo negativo.
      if (operator == '−') _tokens.add(operator);
      return;
    }
    _tokens.add(operator);
  }

  void inputParenthesis(String parenthesis) {
    _hasError = false;
    if (parenthesis == '(') {
      _startNewIfEvaluated();
      _addValue('(');
    } else if (!_isEvaluated && _openParentheses > 0 && _endsWithValue) {
      _tokens.add(')');
    }
  }

  /// sin, cos, tan, ln, log o √: se escribe con su paréntesis, p. ej. `sin(`.
  void inputFunction(String name) {
    _hasError = false;
    _startNewIfEvaluated();
    _addValue('$name(');
  }

  /// `π` o `e`.
  void inputConstant(String name) {
    _hasError = false;
    _startNewIfEvaluated();
    _addValue(name);
  }

  /// Operadores que van detrás del número: `²`, `!`, `%` y `⁻¹` (1/x).
  void inputPostfix(String operator) {
    _hasError = false;
    _continueFromResult();
    if (_endsWithValue) _tokens.add(operator);
  }

  void backspace() {
    _hasError = false;
    _isEvaluated = false; // Tras `=` permite corregir la expresión.
    if (_tokens.isEmpty) return;
    final last = _tokens.last;
    if (_isEditableNumber(last) && last.length > 1) {
      _tokens.last = last.substring(0, last.length - 1);
    } else {
      _tokens.removeLast();
    }
  }

  /// Borra la expresión (no el historial).
  void clear() {
    _tokens.clear();
    _result = '';
    _isEvaluated = false;
    _hasError = false;
  }

  void evaluate() {
    if (_isEvaluated || _tokens.isEmpty) return;
    if (_tokens.length == 1 && _isNumber(_tokens.first)) return;
    // Cierra automáticamente los paréntesis abiertos: "2 × (3 + 4" → "2 × (3 + 4)".
    while (_openParentheses > 0 && _endsWithValue) {
      _tokens.add(')');
    }
    final value = _tryEvaluate(_tokens);
    if (value == null) {
      _hasError = true;
      return;
    }
    _result = _format(value);
    _isEvaluated = true;
    _history.add(HistoryEntry(expression, _result));
    if (_history.length > maxHistory) _history.removeAt(0);
  }

  void toggleAngleMode() => _isRadians = !_isRadians;

  /// Inserta el resultado de una operación anterior en la expresión.
  void insertResult(String value) {
    _hasError = false;
    _startNewIfEvaluated();
    if (value.startsWith('-') || value.contains('e')) {
      _addValue('(');
      _tokens
        ..add(value)
        ..add(')');
    } else {
      _addValue(value);
    }
  }

  void clearHistory() => _history.clear();

  // ---------------------------------------------------------------------
  // Ayudantes de edición
  // ---------------------------------------------------------------------

  String? get _last => _tokens.isEmpty ? null : _tokens.last;

  static final RegExp _numberPattern = RegExp(
    r'^-?(\d+\.?\d*|\.\d+)(e[+-]?\d+)?$',
  );

  static bool _isNumber(String token) => _numberPattern.hasMatch(token);

  /// Un número que el usuario está escribiendo (no un resultado como -3 o 1e+20).
  static bool _isEditableNumber(String token) =>
      _isNumber(token) && !token.startsWith('-') && !token.contains('e');

  static bool _isFunction(String token) =>
      token.length > 1 && token.endsWith('(');

  /// ¿Termina la expresión en algo con valor (número, `)`, constante, `²`...)?
  bool get _endsWithValue {
    final last = _last;
    return last != null &&
        (_isNumber(last) ||
            last == ')' ||
            constants.contains(last) ||
            postfixOperators.contains(last));
  }

  int get _openParentheses {
    var count = 0;
    for (final token in _tokens) {
      if (token.endsWith('(')) count++;
      if (token == ')') count--;
    }
    return count;
  }

  /// Agrega un valor; si va pegado a otro (2π, 3(4), )( ) inserta `×`.
  void _addValue(String token) {
    if (_endsWithValue) _tokens.add('×');
    _tokens.add(token);
  }

  /// Tras `=`, escribir un número o función empieza una cuenta nueva.
  void _startNewIfEvaluated() {
    if (!_isEvaluated) return;
    _tokens.clear();
    _isEvaluated = false;
  }

  /// Tras `=`, un operador continúa la cuenta usando el resultado.
  void _continueFromResult() {
    if (!_isEvaluated) return;
    _tokens
      ..clear()
      ..add(_result);
    _isEvaluated = false;
  }

  String _preview() {
    if (_tokens.length < 2 || !_endsWithValue) return '';
    final closed = [..._tokens, for (var i = 0; i < _openParentheses; i++) ')'];
    final value = _tryEvaluate(closed);
    return value == null ? '' : _format(value);
  }

  double? _tryEvaluate(List<String> tokens) {
    try {
      final value = _ExpressionParser(tokens, isRadians: _isRadians).parse();
      return value.isFinite ? value : null;
    } on FormatException {
      return null;
    }
  }

  /// Texto para la pantalla: 10 cifras significativas, sin ceros sobrantes
  /// y con notación científica si el número es enorme o diminuto.
  /// El redondeo elimina errores de coma flotante (0.1 + 0.2 → 0.3).
  static String _format(double value) {
    if (value == value.truncateToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    final text = value.toStringAsPrecision(10);
    if (text.contains('e')) {
      final [mantissa, exponent] = text.split('e');
      return '${_stripZeros(mantissa)}e$exponent';
    }
    return _stripZeros(text);
  }

  static String _stripZeros(String text) =>
      text.contains('.') ? text.replaceFirst(RegExp(r'\.?0+$'), '') : text;
}

/// Evalúa una lista de tokens con un analizador recursivo descendente.
/// Cada método resuelve un nivel de prioridad, de menor a mayor:
///
/// 1. `+ −`        → [_sum]
/// 2. `× ÷`        → [_product]
/// 3. `−` (signo)  → [_sign]
/// 4. `^`          → [_power]
/// 5. `² ! % ⁻¹`   → [_postfix]
/// 6. números, constantes, paréntesis y funciones → [_primary]
class _ExpressionParser {
  _ExpressionParser(this.tokens, {required this.isRadians});

  final List<String> tokens;
  final bool isRadians;
  int _position = 0;

  double parse() {
    final value = _sum();
    if (_position != tokens.length) {
      throw const FormatException('Sobran símbolos');
    }
    return value;
  }

  String? get _peek => _position < tokens.length ? tokens[_position] : null;

  String _next() {
    if (_position >= tokens.length) {
      throw const FormatException('Expresión incompleta');
    }
    return tokens[_position++];
  }

  double _sum() {
    var value = _product();
    while (_peek == '+' || _peek == '−') {
      final operator = _next();
      final right = _product();
      value = operator == '+' ? value + right : value - right;
    }
    return value;
  }

  double _product() {
    var value = _sign();
    while (_peek == '×' || _peek == '÷') {
      final operator = _next();
      final right = _sign();
      if (operator == '÷' && right == 0) {
        throw const FormatException('División entre cero');
      }
      value = operator == '×' ? value * right : value / right;
    }
    return value;
  }

  /// Signo negativo con menor prioridad que la potencia: −2² = −4.
  double _sign() {
    if (_peek == '−') {
      _next();
      return -_sign();
    }
    return _power();
  }

  /// Potencia asociativa por la derecha: 2^3^2 = 2^9.
  double _power() {
    final base = _postfix();
    if (_peek == '^') {
      _next();
      return math.pow(base, _sign()).toDouble();
    }
    return base;
  }

  double _postfix() {
    var value = _primary();
    while (true) {
      switch (_peek) {
        case '²':
          value = value * value;
        case '!':
          value = _factorial(value);
        case '%':
          value = value / 100;
        case '⁻¹':
          if (value == 0) throw const FormatException('División entre cero');
          value = 1 / value;
        default:
          return value;
      }
      _position++;
    }
  }

  double _primary() {
    final token = _next();
    if (token == '(') {
      final value = _sum();
      _expect(')');
      return value;
    }
    if (token.endsWith('(')) {
      final argument = _sum();
      _expect(')');
      return _applyFunction(token.substring(0, token.length - 1), argument);
    }
    if (token == 'π') return math.pi;
    if (token == 'e') return math.e;
    final number = double.tryParse(token.endsWith('.') ? '${token}0' : token);
    if (number == null) throw FormatException('Símbolo inesperado: $token');
    return number;
  }

  void _expect(String token) {
    if (_next() != token) throw FormatException('Se esperaba $token');
  }

  double _applyFunction(String name, double x) {
    final angle = isRadians ? x : x * math.pi / 180;
    final double? result = switch (name) {
      'sin' => _cleanTrig(math.sin(angle)),
      'cos' => _cleanTrig(math.cos(angle)),
      // tan(90°), tan(270°)... no existen.
      'tan' =>
        !isRadians && (_round(x) - 90) % 180 == 0
            ? null
            : _cleanTrig(math.tan(angle)),
      'ln' => x > 0 ? math.log(x) : null,
      'log' => x > 0 ? math.log(x) / math.ln10 : null,
      '√' => x >= 0 ? math.sqrt(x) : null,
      _ => throw FormatException('Función desconocida: $name'),
    };
    if (result == null) throw FormatException('$name($x) no está definido');
    return result;
  }

  /// Factorial de enteros entre 0 y 170 (171! ya no cabe en un double).
  static double _factorial(double x) {
    final n = _round(x); // log(1000) da 2.9999999999999996: se trata como 3.
    if (n < 0 || n != n.truncateToDouble() || n > 170) {
      throw const FormatException('Factorial no definido');
    }
    var result = 1.0;
    for (var i = 2; i <= n; i++) {
      result *= i;
    }
    return result;
  }

  static double _round(double x) => double.parse(x.toStringAsPrecision(12));

  /// sin(180°) da 1.2e-16 por la imprecisión de π: se convierte en 0.
  static double _cleanTrig(double value) => value.abs() < 1e-10 ? 0 : value;
}
