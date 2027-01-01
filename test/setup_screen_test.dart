import 'dart:io';

import 'package:bttvstickers/main.dart';
import 'package:bttvstickers/models/keyboard_status.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/settings.dart';
import 'package:bttvstickers/screens/home_screen.dart';
import 'package:bttvstickers/screens/setup_screen.dart';
import 'package:bttvstickers/services/error_reporter.dart';
import 'package:bttvstickers/services/keyboard_setup.dart';
import 'package:bttvstickers/widgets/setup/setup_step.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'fakes/memory_error_reporter.dart';
import 'fakes/memory_keyboard_setup.dart';
import 'fakes/memory_pack_repository.dart';
import 'fakes/memory_settings_repository.dart';

const _waiting = SetupStepState.waiting;
const _current = SetupStepState.current;
const _done = SetupStepState.done;

const _enabled = KeyboardStatus(isEnabled: true);
const _selected = KeyboardStatus(isEnabled: true, isSelected: true);

final _emoteImage = File('assets/icons/icon.png').readAsBytesSync();

List<SetupStepState> _steps(WidgetTester tester) => [
  for (final step in tester.widgetList<SetupStep>(find.byType(SetupStep)))
    step.state,
];

Future<void> _pumpSetup(
  WidgetTester tester,
  MemoryKeyboardSetup keyboardSetup, {
  MemoryErrorReporter? errorReporter,
  double textScale = 1.0,
}) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ErrorReporter>.value(
          value: errorReporter ?? MemoryErrorReporter(),
        ),
        Provider<KeyboardSetup>.value(value: keyboardSetup),
      ],
      child: MaterialApp(
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          child: child!,
        ),
        home: const SetupScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _change(
  WidgetTester tester,
  MemoryKeyboardSetup keyboardSetup,
  KeyboardStatus status,
) async {
  keyboardSetup.change(status);
  await tester.pumpAndSettle();
}

// What Android sends when a keyboard puts an image in the focused field
Future<void> _sendImage(WidgetTester tester) async {
  await tester.showKeyboard(find.byType(TextField));
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.textInput.name,
    SystemChannels.textInput.codec.encodeMethodCall(
      MethodCall('TextInputClient.performAction', [
        -1,
        'TextInputAction.commitContent',
        {
          'mimeType': 'image/png',
          'uri': 'content://emote.png',
          'data': _emoteImage,
        },
      ]),
    ),
    (_) {},
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpApp(WidgetTester tester, {required bool needsSetup}) async {
  await http.runWithClient(() async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ErrorReporter>(create: (context) => MemoryErrorReporter()),
          Provider<KeyboardSetup>(create: (context) => MemoryKeyboardSetup()),
          ChangeNotifierProvider(
            create: (context) => Settings(MemorySettingsRepository()),
          ),
          ChangeNotifierProvider(
            create: (context) => Pack(MemoryPackRepository()),
          ),
        ],
        child: App(needsSetup: needsSetup),
      ),
    );
    await tester.pumpAndSettle();
  }, () => MockClient((_) async => http.Response('[]', 200)));
}

void main() {
  testWidgets('Each step ticks itself off as the phone changes', (
    tester,
  ) async {
    final keyboardSetup = MemoryKeyboardSetup();
    await _pumpSetup(tester, keyboardSetup);
    expect(_steps(tester), [_current, _waiting, _waiting]);

    await tester.tap(find.text('Open keyboard settings'));
    expect(_steps(tester), [_current, _waiting, _waiting]);
    await _change(tester, keyboardSetup, _enabled);
    expect(_steps(tester), [_done, _current, _waiting]);

    await tester.tap(find.text('Choose keyboard'));
    await _change(tester, keyboardSetup, _selected);
    expect(_steps(tester), [_done, _done, _current]);
    expect(keyboardSetup.calls, ['settings', 'chooser']);
    expect(tester.testTextInput.isVisible, isTrue);

    await _sendImage(tester);
    expect(_steps(tester), [_done, _done, _done]);
    expect(find.bySemanticsLabel('The emote you sent'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('Steps follow the phone back when the keyboard is turned off', (
    tester,
  ) async {
    final keyboardSetup = MemoryKeyboardSetup(_selected);
    await _pumpSetup(tester, keyboardSetup);
    expect(_steps(tester), [_done, _done, _current]);
    // Opened again from the settings, so the keyboard doesn't cover the steps
    expect(tester.testTextInput.isVisible, isFalse);

    await _change(tester, keyboardSetup, const KeyboardStatus());
    expect(_steps(tester), [_current, _waiting, _waiting]);
  });

  testWidgets('A finished setup stays finished after switching keyboards', (
    tester,
  ) async {
    final keyboardSetup = MemoryKeyboardSetup(_selected);
    await _pumpSetup(tester, keyboardSetup);
    await _sendImage(tester);
    await _change(tester, keyboardSetup, _enabled);
    expect(_steps(tester), [_done, _done, _done]);
  });

  testWidgets('An emote typed as its name counts as sent', (tester) async {
    await _pumpSetup(tester, MemoryKeyboardSetup(_selected));
    await tester.enterText(find.byType(TextField), 'monkaS ');
    await tester.pumpAndSettle();
    expect(_steps(tester), [_done, _done, _done]);
  });

  testWidgets('Keyboard settings that cannot open say so', (tester) async {
    final reporter = MemoryErrorReporter();
    await _pumpSetup(
      tester,
      MemoryKeyboardSetup()..failSettings = true,
      errorReporter: reporter,
    );
    await tester.tap(find.text('Open keyboard settings'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't open the keyboard settings"), findsOneWidget);
    expect(reporter.reports.single.fatal, isFalse);
  });

  for (final (size, textScale) in [
    (const Size(320, 568), 2.0),
    (const Size(412, 800), 1.0),
    (const Size(800, 360), 1.0),
  ]) {
    testWidgets('Every step fits at $size, text scale $textScale', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final keyboardSetup = MemoryKeyboardSetup();
      await _pumpSetup(tester, keyboardSetup, textScale: textScale);
      await _change(tester, keyboardSetup, _enabled);
      await _change(tester, keyboardSetup, _selected);
      await _sendImage(tester);
      expect(tester.takeException(), isNull);
      // The box is scrolled into view when it gets the focus
      expect(find.byType(TextField).hitTestable(), findsOneWidget);
    });
  }

  testWidgets('The setup opens over the home screen when it is needed', (
    tester,
  ) async {
    await _pumpApp(tester, needsSetup: true);
    expect(find.byType(SetupScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(SetupScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('The app opens on the home screen once the keyboard is on', (
    tester,
  ) async {
    await _pumpApp(tester, needsSetup: false);
    expect(find.byType(SetupScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
