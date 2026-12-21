import 'package:bttvstickers/services/settings_repository.dart';
import 'package:material_ui/material_ui.dart';

class Settings extends ChangeNotifier {
  Settings(this._repository);

  final SettingsRepository _repository;
  ThemeMode _theme = ThemeMode.system;

  ThemeMode get theme => _theme;

  /// Reads the saved settings, once, before the app is shown.
  Future<void> load() async {
    _theme = await _repository.loadTheme() ?? ThemeMode.system;
    notifyListeners();
  }

  /// Done once the setting is written.
  Future<void> setTheme(ThemeMode theme) {
    _theme = theme;
    notifyListeners();
    return _repository.saveTheme(theme);
  }
}
