import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/utils/enum_from_string.dart';
import 'package:bttvstickers/utils/json_file.dart';
import 'package:material_ui/material_ui.dart';

/// Where the app's settings are kept.
abstract interface class SettingsRepository {
  /// Null when no theme was saved.
  Future<ThemeMode?> loadTheme();

  Future<void> saveTheme(ThemeMode theme);
}

/// Keeps the settings in settings.json, in the shape earlier versions saved.
class FileSettingsRepository implements SettingsRepository {
  FileSettingsRepository({JsonFile? file})
    : _file = file ?? JsonFile(kSettingsFileName);

  final JsonFile _file;

  @override
  Future<ThemeMode?> loadTheme() async {
    final theme = (await _file.read())?['theme'];
    if (theme is! String) return null;
    return enumFromString(ThemeMode.values, theme);
  }

  @override
  Future<void> saveTheme(ThemeMode theme) =>
      _file.write({'theme': theme.toString()});
}
