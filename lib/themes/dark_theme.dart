import 'package:material_ui/material_ui.dart';

ThemeData buildDarkTheme() {
  return ThemeData.dark(useMaterial3: false).copyWith(
    textTheme: ThemeData.dark(useMaterial3: false)
        .textTheme
        .copyWith(
          titleMedium: const TextStyle(
            fontSize: 12.0,
            fontWeight: FontWeight.w600,
          ),
          titleSmall: const TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w300,
          ),
          headlineSmall: const TextStyle(
            fontSize: 22.0,
            fontWeight: FontWeight.w900,
          ),
          titleLarge: const TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
          ),
        )
        .apply(
          fontFamily: 'Inter',
        ),
    hintColor: const Color(0xffadaaa5),
    scaffoldBackgroundColor: const Color(0xff0e0e10),
    cardColor: const Color(0xff464649),
    secondaryHeaderColor: const Color(0xff1f1f23),
    colorScheme: ThemeData.dark(useMaterial3: false)
        .colorScheme
        .copyWith(secondary: const Color(0xff64ffda)),
  );
}
