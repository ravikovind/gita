
import 'package:material_ui/material_ui.dart';

const lightColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xff8f4e00),
  surfaceTint: Color(0xff8f4e00),
  onPrimary: Color(0xffffffff),
  primaryContainer: Color(0xffffa757),
  onPrimaryContainer: Color(0xff492500),
  secondary: Color(0xff81552d),
  onSecondary: Color(0xffffffff),
  secondaryContainer: Color(0xffffcba1),
  onSecondaryContainer: Color(0xff5d3712),
  tertiary: Color(0xff5c6300),
  onTertiary: Color(0xffffffff),
  tertiaryContainer: Color(0xffb8c43b),
  onTertiaryContainer: Color(0xff2d3100),
  error: Color(0xffba1a1a),
  onError: Color(0xffffffff),
  errorContainer: Color(0xffffdad6),
  onErrorContainer: Color(0xff410002),
  surface: Color(0xfffff8f5),
  onSurface: Color(0xff231a13),
  onSurfaceVariant: Color(0xff554336),
  outline: Color(0xff887364),
  outlineVariant: Color(0xffdbc2b0),
  shadow: Color(0xff000000),
  scrim: Color(0xff000000),
  inverseSurface: Color(0xff392e27),
  inversePrimary: Color(0xffffb77a),
  primaryFixed: Color(0xffffdcc2),
  onPrimaryFixed: Color(0xff2e1500),
  primaryFixedDim: Color(0xffffb77a),
  onPrimaryFixedVariant: Color(0xff6d3a00),
  secondaryFixed: Color(0xffffdcc2),
  onSecondaryFixed: Color(0xff2e1500),
  secondaryFixedDim: Color(0xfff5bb8b),
  onSecondaryFixedVariant: Color(0xff653d18),
  tertiaryFixed: Color(0xffdfec5e),
  onTertiaryFixed: Color(0xff1a1d00),
  tertiaryFixedDim: Color(0xffc3cf45),
  onTertiaryFixedVariant: Color(0xff454b00),
  surfaceDim: Color(0xffe8d7cb),
  surfaceBright: Color(0xfffff8f5),
  surfaceContainerLowest: Color(0xffffffff),
  surfaceContainerLow: Color(0xfffff1e8),
  surfaceContainer: Color(0xfffdebdf),
  surfaceContainerHigh: Color(0xfff7e5d9),
  surfaceContainerHighest: Color(0xfff1dfd3),
);

const darkColorScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xffffcba1),
  surfaceTint: Color(0xffffb77a),
  onPrimary: Color(0xff4c2700),
  primaryContainer: Color(0xfff8932d),
  onPrimaryContainer: Color(0xff361a00),
  secondary: Color(0xfff5bb8b),
  onSecondary: Color(0xff4b2804),
  secondaryContainer: Color(0xff5a340f),
  onSecondaryContainer: Color(0xffffc595),
  tertiary: Color(0xffd0dd52),
  onTertiary: Color(0xff2f3300),
  tertiaryContainer: Color(0xffa7b32a),
  onTertiaryContainer: Color(0xff1f2200),
  error: Color(0xffffb4ab),
  onError: Color(0xff690005),
  errorContainer: Color(0xff93000a),
  onErrorContainer: Color(0xffffdad6),
  surface: Color(0xff1a120b),
  onSurface: Color(0xfff1dfd3),
  onSurfaceVariant: Color(0xffdbc2b0),
  outline: Color(0xffa38d7c),
  outlineVariant: Color(0xff554336),
  shadow: Color(0xff000000),
  scrim: Color(0xff000000),
  inverseSurface: Color(0xfff1dfd3),
  inversePrimary: Color(0xff8f4e00),
  primaryFixed: Color(0xffffdcc2),
  onPrimaryFixed: Color(0xff2e1500),
  primaryFixedDim: Color(0xffffb77a),
  onPrimaryFixedVariant: Color(0xff6d3a00),
  secondaryFixed: Color(0xffffdcc2),
  onSecondaryFixed: Color(0xff2e1500),
  secondaryFixedDim: Color(0xfff5bb8b),
  onSecondaryFixedVariant: Color(0xff653d18),
  tertiaryFixed: Color(0xffdfec5e),
  onTertiaryFixed: Color(0xff1a1d00),
  tertiaryFixedDim: Color(0xffc3cf45),
  onTertiaryFixedVariant: Color(0xff454b00),
  surfaceDim: Color(0xff1a120b),
  surfaceBright: Color(0xff42372f),
  surfaceContainerLowest: Color(0xff140d07),
  surfaceContainerLow: Color(0xff231a13),
  surfaceContainer: Color(0xff271e17),
  surfaceContainerHigh: Color(0xff322820),
  surfaceContainerHighest: Color(0xff3d332b),
);

class MaterialTheme {
  final TextTheme textTheme;

  const MaterialTheme(this.textTheme);

  static ColorScheme lightScheme() => lightColorScheme;
  ThemeData light([TextSizeMode textSizeMode = TextSizeMode.normal]) =>
      theme(lightScheme(), textSizeMode);

  static ColorScheme darkScheme() => darkColorScheme;
  ThemeData dark([TextSizeMode textSizeMode = TextSizeMode.normal]) =>
      theme(darkScheme(), textSizeMode);

  /// Get font scale multiplier based on TextSizeMode
  static double getFontScale(TextSizeMode mode) {
    switch (mode) {
      case TextSizeMode.small:
        return 0.85;
      case TextSizeMode.normal:
        return 1.0;
      case TextSizeMode.large:
        return 1.25;
      case TextSizeMode.xl:
        return 1.50;
    }
  }

  /// Apply font scaling to TextTheme
  TextTheme _scaleTextTheme(TextTheme base, double scale) {
    return TextTheme(
      displayLarge: base.displayLarge
          ?.copyWith(fontSize: (base.displayLarge?.fontSize ?? 57) * scale),
      displayMedium: base.displayMedium
          ?.copyWith(fontSize: (base.displayMedium?.fontSize ?? 45) * scale),
      displaySmall: base.displaySmall
          ?.copyWith(fontSize: (base.displaySmall?.fontSize ?? 36) * scale),
      headlineLarge: base.headlineLarge
          ?.copyWith(fontSize: (base.headlineLarge?.fontSize ?? 32) * scale),
      headlineMedium: base.headlineMedium
          ?.copyWith(fontSize: (base.headlineMedium?.fontSize ?? 28) * scale),
      headlineSmall: base.headlineSmall
          ?.copyWith(fontSize: (base.headlineSmall?.fontSize ?? 24) * scale),
      titleLarge: base.titleLarge
          ?.copyWith(fontSize: (base.titleLarge?.fontSize ?? 22) * scale),
      titleMedium: base.titleMedium
          ?.copyWith(fontSize: (base.titleMedium?.fontSize ?? 16) * scale),
      titleSmall: base.titleSmall
          ?.copyWith(fontSize: (base.titleSmall?.fontSize ?? 14) * scale),
      bodyLarge: base.bodyLarge
          ?.copyWith(fontSize: (base.bodyLarge?.fontSize ?? 16) * scale),
      bodyMedium: base.bodyMedium
          ?.copyWith(fontSize: (base.bodyMedium?.fontSize ?? 14) * scale),
      bodySmall: base.bodySmall
          ?.copyWith(fontSize: (base.bodySmall?.fontSize ?? 12) * scale),
      labelLarge: base.labelLarge
          ?.copyWith(fontSize: (base.labelLarge?.fontSize ?? 14) * scale),
      labelMedium: base.labelMedium
          ?.copyWith(fontSize: (base.labelMedium?.fontSize ?? 12) * scale),
      labelSmall: base.labelSmall
          ?.copyWith(fontSize: (base.labelSmall?.fontSize ?? 11) * scale),
    );
  }

  ThemeData theme(ColorScheme colorScheme,
      [TextSizeMode textSizeMode = TextSizeMode.normal]) {
    final scale = getFontScale(textSizeMode);
    final scaledTextTheme = _scaleTextTheme(textTheme, scale);

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      textTheme: scaledTextTheme.apply(
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      ),
      scaffoldBackgroundColor: colorScheme.surface,
      canvasColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: scaledTextTheme.headlineLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.bold,
        ),
        actionsIconTheme: IconThemeData(
          color: colorScheme.onSurface,
        ),
        iconTheme: IconThemeData(
          color: colorScheme.onSurface,
        ),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: scaledTextTheme.labelLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.bold,
        ),
        subtitleTextStyle: scaledTextTheme.labelMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.bold,
          letterSpacing: 2.0,
          wordSpacing: 2.0,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        dismissDirection: DismissDirection.startToEnd,
        showCloseIcon: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.zero),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all<Color>(
            colorScheme.primary,
          ),
          foregroundColor: WidgetStateProperty.all<Color>(
            colorScheme.onPrimary,
          ),
          iconColor: WidgetStateProperty.all<Color>(
            colorScheme.onPrimary,
          ),
          minimumSize: WidgetStateProperty.all<Size>(
            const Size(double.infinity, 56.0),
          ),
          textStyle: WidgetStateProperty.all<TextStyle?>(
            scaledTextTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          shape: WidgetStateProperty.all<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.all<Color>(
            colorScheme.tertiary,
          ),
          iconColor: WidgetStateProperty.all<Color>(
            colorScheme.tertiary,
          ),
          textStyle: WidgetStateProperty.all<TextStyle?>(
            scaledTextTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.tertiary,
            ),
          ),
          shape: WidgetStateProperty.all<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
          ),
          side: WidgetStateProperty.all<BorderSide>(
            BorderSide(
              color: colorScheme.tertiary,
              width: 2.0,
            ),
          ),
        ),
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: WidgetStateProperty.all<double?>(0.0),
        shape: WidgetStateProperty.all<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: Map<TargetPlatform, PageTransitionsBuilder>.fromIterable(
          TargetPlatform.values,
          value: (_) => const FadeUpwardsPageTransitionsBuilder(),
        ),
      ),
    );
  }
}

enum TextSizeMode { small, normal, large, xl }
