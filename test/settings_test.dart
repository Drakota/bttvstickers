import 'dart:io';

import 'package:bttvstickers/models/settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/memory_settings_repository.dart';

void main() {
  test('The theme follows the system until one is saved', () async {
    final settings = Settings(MemorySettingsRepository());
    await settings.load();
    expect(settings.theme, ThemeMode.system);
  });

  test('A chosen theme is saved and loads back', () async {
    final repository = MemorySettingsRepository();
    final settings = Settings(repository);
    await settings.load();
    await settings.setTheme(ThemeMode.dark);
    expect(settings.theme, ThemeMode.dark);
    expect(repository.theme, ThemeMode.dark);

    final reloaded = Settings(repository);
    await reloaded.load();
    expect(reloaded.theme, ThemeMode.dark);
  });

  test('A theme that fails to save is not applied', () async {
    final repository = MemorySettingsRepository()..theme = ThemeMode.light;
    final settings = Settings(repository);
    await settings.load();
    repository.failSaves = true;
    await expectLater(
      settings.setTheme(ThemeMode.dark),
      throwsA(isA<FileSystemException>()),
    );
    expect(settings.theme, ThemeMode.light);
  });
}
