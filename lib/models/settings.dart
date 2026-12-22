import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/services/settings_repository.dart';
import 'package:material_ui/material_ui.dart';

class Settings extends ChangeNotifier {
  Settings(this._repository);

  final SettingsRepository _repository;
  ThemeMode _theme = kDefaultTheme;

  ThemeMode get theme => _theme;

  /// Reads the saved settings, once, before the app is shown.
  Future<void> load() async {
    _theme = await _repository.loadTheme() ?? kDefaultTheme;
    notifyListeners();
  }

  Future<void> setTheme(ThemeMode theme) async {
    await _repository.saveTheme(theme);
    _theme = theme;
    notifyListeners();
  }
}
