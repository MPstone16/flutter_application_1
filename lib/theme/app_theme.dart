import 'package:material_ui/material_ui.dart';

/// Colores de fondo y texto de un tipo de tecla.
class KeyColors {
  const KeyColors(this.background, this.foreground);

  final Color background;
  final Color foreground;

  static KeyColors lerp(KeyColors a, KeyColors b, double t) => KeyColors(
    Color.lerp(a.background, b.background, t)!,
    Color.lerp(a.foreground, b.foreground, t)!,
  );
}

/// Paleta propia de la calculadora, tomada del diseño de referencia.
///
/// Es una [ThemeExtension]: viaja dentro del [ThemeData] y se lee con
/// `context.calculatorColors`. Gracias a [lerp], al cambiar entre modo claro
/// y oscuro los colores se mezclan de forma animada en vez de saltar.
class CalculatorColors extends ThemeExtension<CalculatorColors> {
  const CalculatorColors({
    required this.background,
    required this.primaryText,
    required this.secondaryText,
    required this.divider,
    required this.keyShadow,
    required this.numberKey,
    required this.functionKey,
    required this.clearKey,
    required this.operatorKey,
    required this.equalsKey,
    required this.scientificKey,
  });

  final Color background;
  final Color primaryText;
  final Color secondaryText;
  final Color divider;
  final Color keyShadow;
  final KeyColors numberKey;
  final KeyColors functionKey;
  final KeyColors clearKey;
  final KeyColors operatorKey;
  final KeyColors equalsKey;
  final KeyColors scientificKey;

  static const light = CalculatorColors(
    background: Color(0xFFEDEDED),
    primaryText: Color(0xFF2B2B2B),
    secondaryText: Color(0xFF9A9A9A),
    divider: Color(0xFFD2D2D2),
    keyShadow: Color(0x22000000),
    numberKey: KeyColors(Color(0xFFFAFAFA), Color(0xFF3A3A3A)),
    functionKey: KeyColors(Color(0xFFB5E5E2), Color(0xFF285E5A)),
    clearKey: KeyColors(Color(0xFF1CBDB4), Color(0xFFFFFFFF)),
    operatorKey: KeyColors(Color(0xFFC4AFC2), Color(0xFF3E0B3D)),
    equalsKey: KeyColors(Color(0xFF3E0B3D), Color(0xFFFFFFFF)),
    scientificKey: KeyColors(Color(0xFFDDE8E7), Color(0xFF285E5A)),
  );

  static const dark = CalculatorColors(
    background: Color(0xFF2A2E2E),
    primaryText: Color(0xFFF0F0F0),
    secondaryText: Color(0xFF8A9090),
    divider: Color(0xFF454B4B),
    keyShadow: Color(0x33000000),
    numberKey: KeyColors(Color(0xFF393F3F), Color(0xFFE6E6E6)),
    functionKey: KeyColors(Color(0xFF1F4C49), Color(0xFFA8E8E3)),
    clearKey: KeyColors(Color(0xFF1CBDB4), Color(0xFF0E2E2C)),
    operatorKey: KeyColors(Color(0xFF3A1A37), Color(0xFFEAD6E8)),
    equalsKey: KeyColors(Color(0xFF4C0B4A), Color(0xFFFFFFFF)),
    scientificKey: KeyColors(Color(0xFF323838), Color(0xFFA8E8E3)),
  );

  @override
  CalculatorColors copyWith({
    Color? background,
    Color? primaryText,
    Color? secondaryText,
    Color? divider,
    Color? keyShadow,
    KeyColors? numberKey,
    KeyColors? functionKey,
    KeyColors? clearKey,
    KeyColors? operatorKey,
    KeyColors? equalsKey,
    KeyColors? scientificKey,
  }) {
    return CalculatorColors(
      background: background ?? this.background,
      primaryText: primaryText ?? this.primaryText,
      secondaryText: secondaryText ?? this.secondaryText,
      divider: divider ?? this.divider,
      keyShadow: keyShadow ?? this.keyShadow,
      numberKey: numberKey ?? this.numberKey,
      functionKey: functionKey ?? this.functionKey,
      clearKey: clearKey ?? this.clearKey,
      operatorKey: operatorKey ?? this.operatorKey,
      equalsKey: equalsKey ?? this.equalsKey,
      scientificKey: scientificKey ?? this.scientificKey,
    );
  }

  @override
  CalculatorColors lerp(CalculatorColors? other, double t) {
    if (other == null) return this;
    return CalculatorColors(
      background: Color.lerp(background, other.background, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      keyShadow: Color.lerp(keyShadow, other.keyShadow, t)!,
      numberKey: KeyColors.lerp(numberKey, other.numberKey, t),
      functionKey: KeyColors.lerp(functionKey, other.functionKey, t),
      clearKey: KeyColors.lerp(clearKey, other.clearKey, t),
      operatorKey: KeyColors.lerp(operatorKey, other.operatorKey, t),
      equalsKey: KeyColors.lerp(equalsKey, other.equalsKey, t),
      scientificKey: KeyColors.lerp(scientificKey, other.scientificKey, t),
    );
  }
}

/// Temas claro y oscuro de la aplicación.
abstract final class AppTheme {
  static final ThemeData light = _build(
    Brightness.light,
    CalculatorColors.light,
  );
  static final ThemeData dark = _build(Brightness.dark, CalculatorColors.dark);

  static ThemeData _build(Brightness brightness, CalculatorColors colors) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1CBDB4),
        brightness: brightness,
        surface: colors.background,
      ),
      scaffoldBackgroundColor: colors.background,
      extensions: [colors],
    );
  }
}

extension CalculatorColorsContext on BuildContext {
  CalculatorColors get calculatorColors =>
      Theme.of(this).extension<CalculatorColors>()!;
}
