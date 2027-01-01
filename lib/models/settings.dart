import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/services/settings_repository.dart';
import 'package:material_ui/material_ui.dart';

class Settings extends ChangeNotifier {
  Settings(this._repository);

  final SettingsRepository _repository;
  ThemeMode _theme = kDefaultTheme;
  bool _pauseAnimations = false;

  ThemeMode get theme => _theme;
  bool get pauseAnimations => _pauseAnimations;

  /// Reads the saved settings, once, before the app is shown.
  Future<void> load() async {
    _theme = await _repository.loadTheme() ?? kDefaultTheme;
    _pauseAnimations = await _repository.loadPauseAnimations();
    notifyListeners();
  }

  Future<void> setTheme(ThemeMode theme) async {
    await _repository.saveTheme(theme);
    _theme = theme;
    notifyListeners();
  }

  Future<void> setPauseAnimations(bool pause) async {
    await _repository.savePauseAnimations(pause);
    _pauseAnimations = pause;
    notifyListeners();
  }
}
