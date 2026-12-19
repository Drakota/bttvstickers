import 'package:material_ui/material_ui.dart';

ThemeData buildLightTheme() {
  return ThemeData.light(useMaterial3: false).copyWith(
    textTheme: ThemeData.light(useMaterial3: false)
        .textTheme
        .copyWith(
          titleMedium: const TextStyle(
            fontSize: 12.0,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
          titleSmall: const TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w300,
            color: Colors.black,
          ),
          headlineSmall: const TextStyle(
            fontSize: 22.0,
            fontWeight: FontWeight.w900,
            color: Colors.black,
          ),
          titleLarge: const TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        )
        .apply(
          fontFamily: 'Inter',
        ),
    hintColor: const Color(0xffcbcbd0),
    scaffoldBackgroundColor: Colors.white,
    cardColor: const Color(0xffe5e5e5),
    secondaryHeaderColor: const Color(0xffefeff1),
    colorScheme: ThemeData.light(useMaterial3: false)
        .colorScheme
        .copyWith(secondary: const Color(0xff4fdde8)),
  );
}
