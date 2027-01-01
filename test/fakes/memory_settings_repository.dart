import 'dart:io';

import 'package:bttvstickers/services/settings_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the settings in memory, so tests never touch the disk.
class MemorySettingsRepository implements SettingsRepository {
  ThemeMode? theme;
  bool pauseAnimations = false;
  bool failSaves = false;

  @override
  Future<ThemeMode?> loadTheme() async => theme;

  @override
  Future<void> saveTheme(ThemeMode theme) async {
    if (failSaves) throw const FileSystemException("disk full");
    this.theme = theme;
  }

  @override
  Future<bool> loadPauseAnimations() async => pauseAnimations;

  @override
  Future<void> savePauseAnimations(bool pause) async {
    if (failSaves) throw const FileSystemException("disk full");
    pauseAnimations = pause;
  }
}
