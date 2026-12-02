/// Lógica pura de la calculadora (sin Flutter).
///
/// Separarla de la interfaz permite probarla con tests unitarios y deja a
/// los widgets solo la tarea de mostrar el estado y avisar de los toques.
///
/// Funciona como una calculadora de bolsillo: cada operación se resuelve al
/// pulsar el siguiente operador (ejecución inmediata), por lo que
/// `2 + 3 × 4 =` da 20.
class CalculatorEngine {
  static const int maxDigits = 15;
  static const String errorText = 'Error';

  String _display = '0';
  String _expression = '';
  double? _accumulator;
  String? _pendingOperator;
  bool _startNewNumber = true;
  bool _hasError = false;

  /// Número que se muestra en grande.
  String get display => _display;

  /// Operación en curso que se muestra encima del número (p. ej. "12 +").
  String get expression => _expression;

  /// Operador que se resalta en el teclado mientras se espera el segundo número.
  String? get activeOperator => _startNewNumber ? _pendingOperator : null;

  double get _currentValue {
    final text = _display.endsWith('.')
        ? _display.substring(0, _display.length - 1)
        : _display;
    return double.parse(text);
  }

  void inputDigit(String digit) {
    if (_hasError) clear();
    if (_startNewNumber) {
      _display = digit;
      _startNewNumber = false;
    } else if (_display == '0') {
      _display = digit;
    } else if (_display.replaceAll(RegExp(r'[-.]'), '').length < maxDigits) {
      _display += digit;
    }
  }

  void inputDecimal() {
    if (_hasError) clear();
    if (_startNewNumber) {
      _display = '0.';
      _startNewNumber = false;
    } else if (!_display.contains('.')) {
      _display += '.';
    }
  }

  void setOperator(String operator) {
    if (_hasError) return;
    final current = _currentValue;
    if (_pendingOperator != null && !_startNewNumber) {
      // Encadenar: 5 + 3 + ...  resuelve 5 + 3 antes de seguir.
      final result = _compute(_accumulator!, current, _pendingOperator!);
      if (result == null) return;
      _accumulator = result;
      _display = _format(result);
    } else if (_pendingOperator == null) {
      _accumulator = current;
    }
    // Si ya había operador y no se escribió número, solo se cambia el operador.
    _pendingOperator = operator;
    _startNewNumber = true;
    _expression = '${_format(_accumulator!)} $operator';
  }

  void calculate() {
    if (_hasError || _pendingOperator == null) return;
    final current = _currentValue;
    final result = _compute(_accumulator!, current, _pendingOperator!);
    if (result == null) return;
    _expression =
        '${_format(_accumulator!)} $_pendingOperator ${_format(current)} =';
    _display = _format(result);
    _accumulator = null;
    _pendingOperator = null;
    _startNewNumber = true;
  }

  void clear() {
    _display = '0';
    _expression = '';
    _accumulator = null;
    _pendingOperator = null;
    _startNewNumber = true;
    _hasError = false;
  }

  void toggleSign() {
    if (_hasError || _display == '0' || _display == '0.') return;
    _display = _display.startsWith('-') ? _display.substring(1) : '-$_display';
  }

  /// Con + o − pendiente calcula el porcentaje del primer número
  /// (200 + 10 % → 20); en otro caso divide entre 100.
  void percent() {
    if (_hasError) return;
    final current = _currentValue;
    final usesBase =
        _accumulator != null &&
        (_pendingOperator == '+' || _pendingOperator == '−');
    final value = usesBase ? _accumulator! * current / 100 : current / 100;
    _display = _format(value);
    _startNewNumber = false;
  }

  void backspace() {
    if (_hasError || _startNewNumber) return;
    final isLastDigit =
        _display.length == 1 ||
        (_display.length == 2 && _display.startsWith('-'));
    _display = isLastDigit ? '0' : _display.substring(0, _display.length - 1);
  }

  /// Devuelve `null` y deja la calculadora en estado de error si la
  /// operación no tiene resultado válido (división entre cero, desbordamiento).
  double? _compute(double a, double b, String operator) {
    final result = switch (operator) {
      '+' => a + b,
      '−' => a - b,
      '×' => a * b,
      '÷' => b == 0 ? double.nan : a / b,
      _ => throw ArgumentError('Operador desconocido: $operator'),
    };
    if (!result.isFinite) {
      clear();
      _display = errorText;
      _hasError = true;
      return null;
    }
    return result;
  }

  /// Quita decimales innecesarios y redondea errores de coma flotante
  /// (0.1 + 0.2 se muestra como 0.3).
  static String _format(double value) {
    if (value == value.truncateToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    final text = value.toStringAsPrecision(10);
    if (text.contains('e') || !text.contains('.')) return text;
    return text.replaceFirst(RegExp(r'\.?0+$'), '');
  }
}
