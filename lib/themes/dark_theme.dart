import 'package:bttvstickers/themes/app_theme.dart';
import 'package:material_ui/material_ui.dart';

const _accent = Color(0xff64ffda);

ThemeData buildDarkTheme() {
  return buildAppTheme(
    const ColorScheme.dark(
      primary: _accent,
      onPrimary: Colors.black,
      secondary: _accent,
      onSecondary: Colors.black,
      surface: Color(0xff0e0e10),
      onSurface: Colors.white,
      surfaceContainer: Color(0xff1f1f23),
      surfaceContainerHighest: Color(0xff464649),
      onSurfaceVariant: Color(0xffe5e5e5),
      outline: Color(0xffadaaa5),
    ),
  );
}
