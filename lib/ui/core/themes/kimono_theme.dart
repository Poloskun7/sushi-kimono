import 'package:material_ui/material_ui.dart';

const kimonoInputSurface = Color(0xFFFFF7F2);
const kimonoStepperSurface = Color(0xFFF2E2DE);

ThemeData buildKimonoTheme() {
  const colors = ColorScheme.light(
    primary: Color(0xFFB3202D),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFFBE1DE),
    onPrimaryContainer: Color(0xFF68101A),
    secondary: Color(0xFF62524D),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFF9E0DB),
    onSecondaryContainer: Color(0xFF711720),
    tertiary: Color(0xFFB3202D),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFBE1DE),
    onTertiaryContainer: Color(0xFF211A18),
    surface: Color(0xFFFBF4EF),
    onSurface: Color(0xFF211A18),
    onSurfaceVariant: Color(0xFF62524D),
    surfaceContainer: Color(0xFFFFFCFA),
    outline: Color(0xFF92746D),
    outlineVariant: Color(0xFFE8D5CE),
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    fontFamily: 'Manrope',
    fontFamilyFallback: const ['Noto Sans Armenian'],
  );

  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: colors.outline),
  );

  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surfaceContainer,
      foregroundColor: colors.onSurface,
      surfaceTintColor: Colors.transparent,
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: colors.surface,
      selectedColor: colors.secondaryContainer,
      shape: const StadiumBorder(),
      showCheckmark: false,
      side: BorderSide(color: colors.outlineVariant),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      labelStyle: base.textTheme.labelLarge!.copyWith(
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.onSecondaryContainer
              : colors.onSurface,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: kimonoInputSurface,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
      errorBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colors.error),
      ),
      focusedErrorBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colors.error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
    textTheme: base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall!.copyWith(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w800,
        fontFamilyFallback: const ['Noto Sans Armenian'],
        color: colors.onSurface,
      ),
      headlineMedium: base.textTheme.headlineMedium!.copyWith(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w800,
        fontFamilyFallback: const ['Noto Sans Armenian'],
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.primary,
        side: BorderSide(color: colors.outlineVariant),
        minimumSize: const Size(48, 48),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(48, 50)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: kimonoInputSurface,
      height: 60,
      indicatorColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 11,
          color: states.contains(WidgetState.selected)
              ? colors.primary
              : colors.onSurfaceVariant,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 21,
          color: states.contains(WidgetState.selected)
              ? colors.primary
              : colors.onSurfaceVariant,
        ),
      ),
    ),
  );
}
