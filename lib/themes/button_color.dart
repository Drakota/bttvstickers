import 'package:material_ui/material_ui.dart';

// ThemeData.buttonColor was removed from Flutter, this keeps the colors
// the light and dark themes used to give it
extension ButtonColor on ThemeData {
  Color get buttonColor => brightness == Brightness.dark
      ? const Color(0xffe5e5e5)
      : const Color(0xff464649);
}
