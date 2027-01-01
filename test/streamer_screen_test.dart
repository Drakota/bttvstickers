import 'dart:convert';
import 'dart:io';

import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/settings.dart';
import 'package:bttvstickers/models/streamer.dart';
import 'package:bttvstickers/screens/streamer_screen.dart';
import 'package:bttvstickers/services/error_reporter.dart';
import 'package:bttvstickers/themes/dark_theme.dart';
import 'package:bttvstickers/widgets/emote_tile.dart';
import 'package:bttvstickers/widgets/error_card.dart';
import 'package:bttvstickers/widgets/streamers/streamer_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'fakes/memory_error_reporter.dart';
import 'fakes/memory_pack_repository.dart';
import 'fakes/memory_settings_repository.dart';
import 'fakes/pending_http_overrides.dart';
import 'fakes/provider_answers.dart';

const _bigSet = EmoteSet(id: 'big', name: 'Emotes', emoteCount: 973);
const _smallSet = EmoteSet(id: 'small', name: 'Halloween', emoteCount: 2);
const _streamer = Streamer(id: '1', name: 'xQc', sets: [_bigSet, _smallSet]);

// Each set has two emotes named after it
http.Response _setAnswer(http.Request request) {
  final id = jsonDecode(request.body)['variables']['id'] as String;
  return emoteSetAnswer([
    for (final i in [1, 2]) (id: '$id$i', alias: '$id$i', nsfw: false),
  ]);
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await _settle(tester);
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  MemoryPackRepository? packRepository,
  MemoryErrorReporter? errorReporter,
}) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ErrorReporter>.value(
          value: errorReporter ?? MemoryErrorReporter(),
        ),
        ChangeNotifierProvider(
          create: (_) => Pack(packRepository ?? MemoryPackRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => Settings(MemorySettingsRepository()),
        ),
      ],
      child: MaterialApp(theme: buildDarkTheme(), home: child),
    ),
  );
  await _settle(tester);
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = PendingHttpOverrides();
  });

  for (final size in [
    const Size(320, 640),
    const Size(412, 800),
    const Size(800, 360),
  ]) {
    testWidgets('Emotes are picked from several sets and saved at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final repository = MemoryPackRepository();
      await http.runWithClient(() async {
        await _pump(
          tester,
          const StreamerScreen(streamer: _streamer),
          packRepository: repository,
        );
        expect(find.text('xQc'), findsOneWidget);
        // Too many to select at once
        expect(find.byTooltip('Select all'), findsNothing);
        await _tap(tester, find.text('big1'));

        await _tap(tester, find.text('Halloween'));
        expect(find.text('big1'), findsNothing);
        await _tap(tester, find.byTooltip('Select all'));
        await _tap(tester, find.textContaining('Save pack'));
        expect(repository.saved.map((emote) => emote.code), [
          'big1',
          'small1',
          'small2',
        ]);
      }, () => MockClient((request) async => _setAnswer(request)));
    });
  }

  testWidgets('A set that fails can be refreshed', (tester) async {
    var failing = true;
    final reporter = MemoryErrorReporter();
    await http.runWithClient(
      () async {
        await _pump(
          tester,
          const StreamerScreen(streamer: _streamer),
          errorReporter: reporter,
        );
        expect(find.byType(ErrorCard), findsOneWidget);
        expect(reporter.reports, hasLength(1));
        failing = false;
        await _tap(tester, find.text('Refresh'));
        expect(find.byType(EmoteTile), findsNWidgets(2));
      },
      () => MockClient(
        (request) async =>
            failing ? http.Response('', 500) : _setAnswer(request),
      ),
    );
  });

  testWidgets('A streamer found by search opens', (tester) async {
    await http.runWithClient(
      () async {
        await _pump(tester, const Scaffold(body: StreamerRow(query: 'xqc')));
        await _tap(tester, find.text('xQc'));
        final context = tester.element(find.byType(StreamerScreen));
        expect(ModalRoute.of(context)?.settings.name, '/streamer');
        expect(find.text('big1'), findsOneWidget);

        await _tap(tester, find.byTooltip('Back'));
        expect(find.byType(StreamerScreen), findsNothing);
      },
      () => MockClient(
        (request) async => request.body.contains('SearchStreamers')
            ? streamersAnswer([
                sevenTvUser(
                  name: 'xQc',
                  sets: [(id: 'big', name: 'Emotes', kind: 'NORMAL', count: 2)],
                ),
              ])
            : _setAnswer(request),
      ),
    );
  });

  final failures = {
    'Being offline': (
      () async => throw const SocketException('offline'),
      reports: 0,
    ),
    'A failed search': (() async => http.Response('', 500), reports: 1),
  };
  for (final MapEntry(key: name, value: (answer, :reports))
      in failures.entries) {
    testWidgets('$name leaves the streamers out', (tester) async {
      final reporter = MemoryErrorReporter();
      await http.runWithClient(() async {
        await _pump(
          tester,
          const Scaffold(body: StreamerRow(query: 'xqc')),
          errorReporter: reporter,
        );
        expect(find.byType(ActionChip), findsNothing);
        expect(reporter.reports, hasLength(reports));
      }, () => MockClient((_) => answer()));
    });
  }
}
