import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/settings.dart';
import 'package:bttvstickers/screens/settings_screen.dart';
import 'package:bttvstickers/services/error_reporter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'fakes/memory_error_reporter.dart';
import 'fakes/memory_pack_repository.dart';
import 'fakes/memory_settings_repository.dart';

const _urlLauncher = MethodChannel('plugins.flutter.io/url_launcher');

final _emote = Emote.fromJson({"id": "1", "code": "Kappa", "imageType": "png"});

void _mockUrlLauncher(
  WidgetTester tester,
  Future<Object?> Function(MethodCall call) handler,
) {
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_urlLauncher, handler);
  addTearDown(() => messenger.setMockMethodCallHandler(_urlLauncher, null));
}

Future<void> _pumpSettings(
  WidgetTester tester, {
  MemoryPackRepository? packRepository,
  MemorySettingsRepository? settingsRepository,
  MemoryErrorReporter? errorReporter,
}) async {
  final pack = Pack(packRepository ?? MemoryPackRepository());
  await pack.load();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ErrorReporter>.value(
          value: errorReporter ?? MemoryErrorReporter(),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              Settings(settingsRepository ?? MemorySettingsRepository()),
        ),
        ChangeNotifierProvider.value(value: pack),
      ],
      child: const MaterialApp(home: SettingsScreen()),
    ),
  );
}

Future<void> _confirmClear(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Clear pack'));
  await tester.tap(find.text('Clear pack'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Clear'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

ThemeMode _selectedTheme(WidgetTester tester) => tester
    .widget<SegmentedButton<ThemeMode>>(find.byType(SegmentedButton<ThemeMode>))
    .selected
    .single;

void main() {
  testWidgets('Rate the app opens the Play Store page outside the app', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    _mockUrlLauncher(tester, (call) async {
      calls.add(call);
      return true;
    });

    await _pumpSettings(tester);
    await tester.tap(find.text('Rate the app'));
    await tester.pump();

    final arguments = calls.single.arguments as Map<Object?, Object?>;
    expect(calls.single.method, 'launch');
    expect(arguments['url'], kStoreListingUrl);
    expect(arguments['useWebView'], isFalse);
    expect(find.byType(SnackBar), findsNothing);
  });

  for (final (name, handler) in [
    ('is refused', (MethodCall _) async => false),
    (
      'throws',
      (MethodCall _) async => throw PlatformException(code: 'NO_ACTIVITY'),
    ),
  ]) {
    testWidgets('Rate the app says so when opening the store $name', (
      tester,
    ) async {
      _mockUrlLauncher(tester, handler);
      await _pumpSettings(tester);
      await tester.tap(find.text('Rate the app'));
      await tester.pumpAndSettle();
      expect(find.text("Couldn't open the Play Store"), findsOneWidget);
    });
  }

  for (final size in [
    const Size(360, 640),
    const Size(412, 800),
    const Size(800, 360),
  ]) {
    testWidgets('A failed clear can be retried at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final repository = MemoryPackRepository([_emote])..failSaves = true;
      final reporter = MemoryErrorReporter();
      await _pumpSettings(
        tester,
        packRepository: repository,
        errorReporter: reporter,
      );

      await _confirmClear(tester);
      expect(find.text("Couldn't clear your pack"), findsOneWidget);
      expect(find.text('Pack cleared'), findsNothing);
      expect(repository.saved, hasLength(1));
      expect(reporter.reports.single.fatal, isFalse);

      repository.failSaves = false;
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Pack cleared'), findsOneWidget);
      expect(repository.saved, isEmpty);
      await tester.pump(kDefaultSnackBarLifetime);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('The failure message goes away on its own', (tester) async {
    await _pumpSettings(
      tester,
      packRepository: MemoryPackRepository([_emote])..failSaves = true,
    );
    await _confirmClear(tester);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('Pausing animated emotes that fails to save can be retried', (
    tester,
  ) async {
    bool isOn() => tester.widget<Switch>(find.byType(Switch)).value;
    final repository = MemorySettingsRepository()..failSaves = true;
    await _pumpSettings(tester, settingsRepository: repository);
    await tester.tap(find.text('Pause animated emotes'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't save the setting"), findsOneWidget);
    expect(isOn(), isFalse);

    repository.failSaves = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(isOn(), isTrue);
    expect(repository.pauseAnimations, isTrue);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(repository.pauseAnimations, isFalse);
  });

  testWidgets('A theme that fails to save can be retried', (tester) async {
    final repository = MemorySettingsRepository()..failSaves = true;
    await _pumpSettings(tester, settingsRepository: repository);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't save the theme"), findsOneWidget);
    expect(_selectedTheme(tester), ThemeMode.system);

    repository.failSaves = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(_selectedTheme(tester), ThemeMode.dark);
    expect(repository.theme, ThemeMode.dark);
    expect(find.byType(SnackBar), findsNothing);
  });
}
