import 'package:material_ui/material_ui.dart';

// Shared Material 3 theme, built from each theme's ColorScheme
ThemeData buildAppTheme(ColorScheme colorScheme) {
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: colorScheme.surface,
    // No colors here, so text uses onSurface
    textTheme: const TextTheme(
      titleMedium: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600),
      titleSmall: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w300),
      headlineSmall: TextStyle(fontSize: 22.0, fontWeight: FontWeight.w900),
      titleLarge: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surfaceContainer,
      // No tint on scroll
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0.0,
      // Keep the drop shadow
      shadowColor: Colors.black,
    ),
    iconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: TextStyle(color: colorScheme.outline),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colorScheme.secondary,
      contentTextStyle: TextStyle(color: colorScheme.onSecondary),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colorScheme.secondary,
      foregroundColor: colorScheme.onSecondary,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.secondary,
        foregroundColor: colorScheme.onSecondary,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colorScheme.secondary,
    ),
  );
}
