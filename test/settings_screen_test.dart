import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/settings.dart';
import 'package:bttvstickers/screens/settings_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'fakes/memory_pack_repository.dart';
import 'fakes/memory_settings_repository.dart';

const _urlLauncher = MethodChannel('plugins.flutter.io/url_launcher');

void main() {
  testWidgets('Rate the app opens the Play Store page outside the app', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _urlLauncher,
      (call) async {
        calls.add(call);
        return true;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        _urlLauncher,
        null,
      ),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (context) => Settings(MemorySettingsRepository()),
          ),
          ChangeNotifierProvider(
            create: (context) => Pack(MemoryPackRepository()),
          ),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.tap(find.text('Rate the app'));
    await tester.pump();

    final arguments = calls.single.arguments as Map<Object?, Object?>;
    expect(calls.single.method, 'launch');
    expect(arguments['url'], kStoreListingUrl);
    expect(arguments['useWebView'], isFalse);
  });
}
