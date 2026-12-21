import 'package:bttvstickers/services/settings_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the settings in memory, so tests never touch the disk.
class MemorySettingsRepository implements SettingsRepository {
  ThemeMode? theme;

  @override
  Future<ThemeMode?> loadTheme() async => theme;

  @override
  Future<void> saveTheme(ThemeMode theme) async => this.theme = theme;
}
