import 'package:bttvstickers/themes/app_theme.dart';
import 'package:material_ui/material_ui.dart';

const _accent = Color(0xff4fdde8);

ThemeData buildLightTheme() {
  return buildAppTheme(
    const ColorScheme.light(
      primary: _accent,
      onPrimary: Colors.black,
      secondary: _accent,
      onSecondary: Colors.black,
      surface: Colors.white,
      onSurface: Colors.black,
      surfaceContainer: Color(0xffefeff1),
      surfaceContainerHighest: Color(0xffe5e5e5),
      onSurfaceVariant: Color(0xff464649),
      outline: Color(0xffcbcbd0),
    ),
  );
}
