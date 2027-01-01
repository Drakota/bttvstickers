import 'dart:io';

import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/settings.dart';
import 'package:bttvstickers/services/settings_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Written by the Play Store version after picking the dark theme
const _savedSettings = '{"theme":"ThemeMode.dark"}';

Future<Settings> _loadSettings() async {
  final settings = Settings(FileSettingsRepository());
  await settings.load();
  return settings;
}

void main() {
  late Directory documents;
  late File settingsFile;

  setUpAll(TestWidgetsFlutterBinding.ensureInitialized);

  setUp(() async {
    documents = await Directory.systemTemp.createTemp('settings_file_test');
    settingsFile = File('${documents.path}/$kSettingsFileName.json');
    await settingsFile.writeAsString(_savedSettings);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => documents.path,
        );
  });

  tearDown(() => documents.delete(recursive: true));

  test('Saved settings load', () async {
    expect((await _loadSettings()).theme, ThemeMode.dark);
  });

  test('Settings are saved in the same format', () async {
    final settings = await _loadSettings();
    await settings.setTheme(ThemeMode.light);
    expect(await settingsFile.readAsString(), '{"theme":"ThemeMode.light"}');
    await settings.setTheme(ThemeMode.dark);
    expect(await settingsFile.readAsString(), _savedSettings);
  });

  test('Pausing animations is saved next to the theme', () async {
    final settings = await _loadSettings();
    expect(settings.pauseAnimations, isFalse);
    await settings.setPauseAnimations(true);
    expect(
      await settingsFile.readAsString(),
      '{"theme":"ThemeMode.dark","pauseAnimations":true}',
    );

    await settings.setTheme(ThemeMode.light);
    final reloaded = await _loadSettings();
    expect(reloaded.theme, ThemeMode.light);
    expect(reloaded.pauseAnimations, isTrue);
  });

  test('Settings saved at the same time are all kept', () async {
    final settings = await _loadSettings();
    await Future.wait([
      settings.setTheme(ThemeMode.light),
      settings.setPauseAnimations(true),
    ]);
    final reloaded = await _loadSettings();
    expect(reloaded.theme, ThemeMode.light);
    expect(reloaded.pauseAnimations, isTrue);
  });

  for (final damaged in ['', '{"theme":', '{}', '{"theme":"neon"}']) {
    test('Damaged settings fall back to the system theme: $damaged', () async {
      await settingsFile.writeAsString(damaged);
      expect((await _loadSettings()).theme, ThemeMode.system);
    });
  }

  test('Without saved settings, the theme follows the system', () async {
    await settingsFile.delete();
    expect((await _loadSettings()).theme, ThemeMode.system);
  });
}
