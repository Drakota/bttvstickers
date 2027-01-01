import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bttvstickers/main.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/saved_pack.dart';
import 'package:bttvstickers/models/settings.dart';
import 'package:bttvstickers/screens/home_screen.dart';
import 'package:bttvstickers/screens/settings_screen.dart';
import 'package:bttvstickers/screens/setup_screen.dart';
import 'package:bttvstickers/services/error_reporter.dart';
import 'package:bttvstickers/services/emotes/fetch_json.dart';
import 'package:bttvstickers/services/keyboard_setup.dart';
import 'package:bttvstickers/themes/dark_theme.dart';
import 'package:bttvstickers/widgets/emote_details.dart';
import 'package:bttvstickers/widgets/emote_tile.dart';
import 'package:bttvstickers/widgets/error_card.dart';
import 'package:bttvstickers/widgets/floating_bar.dart';
import 'package:bttvstickers/widgets/network_card.dart';
import 'package:bttvstickers/widgets/provider_mark.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'fakes/memory_error_reporter.dart';
import 'fakes/memory_keyboard_setup.dart';
import 'fakes/memory_pack_repository.dart';
import 'fakes/memory_settings_repository.dart';
import 'fakes/pending_http_overrides.dart';
import 'fakes/provider_answers.dart';

final _feed = jsonEncode([
  for (var i = 0; i < 100; i++)
    {
      "id": "$i",
      "emote": {"id": "$i", "code": "emote$i", "imageType": "png"},
    },
]);

const _sevenTvPath = "/v4/gql";

final _searchResults = sevenTvAnswer([
  for (var i = 0; i < 100; i++) (id: "$i", name: "emote$i", animated: false),
]);

http.Response _answer(http.Request request) => switch (request.url.host) {
  "7tv.io" when request.body.contains("SearchStreamers") => streamersAnswer([
    sevenTvUser(
      name: "xQc",
      sets: [(id: "1", name: "Emotes", kind: "NORMAL", count: 1)],
    ),
  ]),
  "7tv.io" => _searchResults,
  _ => http.Response(_feed, 200),
};

void _setScreenSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

// A tile that wasn't rebuilt keeps the same widget
List<EmoteTile> _tiles(WidgetTester tester) =>
    tester.widgetList<EmoteTile>(find.byType(EmoteTile)).toList();

int _rebuiltTiles(WidgetTester tester, List<EmoteTile> before) => [
  for (final (i, tile) in _tiles(tester).indexed)
    if (!identical(tile, before[i])) tile,
].length;

Future<void> _pumpApp(
  WidgetTester tester, {
  ErrorReporter? errorReporter,
  MemoryPackRepository? packRepository,
}) async {
  final pack = Pack(packRepository ?? MemoryPackRepository());
  await pack.load();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ErrorReporter>.value(
          value: errorReporter ?? MemoryErrorReporter(),
        ),
        Provider<KeyboardSetup>(create: (context) => MemoryKeyboardSetup()),
        ChangeNotifierProvider(
          create: (context) => Settings(MemorySettingsRepository()),
        ),
        ChangeNotifierProvider.value(value: pack),
      ],
      child: const App(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _withFeed(
  Future<void> Function() body, {
  void Function(http.Request request)? onRequest,
}) => http.runWithClient(
  body,
  () => MockClient((request) async {
    onRequest?.call(request);
    return _answer(request);
  }),
);

// Like [_withFeed], but requests to [path] only finish when the test says so
Future<void> _withPendingRequest(
  String path,
  Future<void> Function(Completer<http.Response> response) body,
) {
  final response = Completer<http.Response>();
  return http.runWithClient(
    () => body(response),
    () => MockClient(
      (request) async => request.url.path.endsWith(path)
          ? await response.future
          : http.Response("[]", 200),
    ),
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

double _scrollPosition(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position
    .pixels;

double _settingsButtonHeight(WidgetTester tester) => tester
    .getSize(
      find
          .ancestor(
            of: find.byTooltip("Settings"),
            matching: find.byType(ClipRect),
          )
          .first,
    )
    .height;

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = PendingHttpOverrides();
  });

  for (final width in [320.0, 360.0, 390.0, 412.0, 430.0]) {
    for (final selected in [false, true]) {
      testWidgets('Emote tile fits at $width, selected: $selected', (
        WidgetTester tester,
      ) async {
        _setScreenSize(tester, Size(width, 800));
        await tester.pumpWidget(
          MaterialApp(
            theme: buildDarkTheme(),
            home: Center(
              child: SizedBox.square(
                // Four columns, with the list's padding and spacing
                dimension: (width - 2 * 10 - 3 * 8) / 4,
                child: EmoteTile(
                  emote: Emote(
                    id: "1",
                    code: "monkaS",
                    imageType: "png",
                    imageUrl: "https://example.com/1.png",
                  ),
                  selected: selected,
                  onTap: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Back closes search', (WidgetTester tester) async {
    await _withFeed(() async {
      await _pumpApp(tester);
      await tester.tap(find.byTooltip("Search"));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byTooltip("Close search"), findsOneWidget);

      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byTooltip("Close search"), findsNothing);
      expect(find.byType(FloatingBar), findsOneWidget);
    });
  });

  testWidgets('Closing search keeps the feed and its position', (
    WidgetTester tester,
  ) async {
    _setScreenSize(tester, const Size(412, 800));
    final requests = <http.Request>[];
    await _withFeed(() async {
      await _pumpApp(tester);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await tester.pump();
      final position = _scrollPosition(tester);
      expect(position, greaterThan(0));

      await _tap(tester, find.byTooltip("Search"));
      // Search has its own list, starting at the top
      expect(_settingsButtonHeight(tester), greaterThan(0));

      await _tap(tester, find.byTooltip("Close search"));
      expect(_scrollPosition(tester), position);
      expect(_settingsButtonHeight(tester), 0);
      expect(requests, hasLength(1));
    }, onRequest: requests.add);
  });

  testWidgets('Emotes picked in search show up in the pack behind it', (
    WidgetTester tester,
  ) async {
    _setScreenSize(tester, const Size(412, 800));
    await _withFeed(() async {
      await _pumpApp(tester);
      await _tap(tester, find.byTooltip("Your pack"));
      await _tap(tester, find.byTooltip("Search"));
      await tester.enterText(find.byType(TextField), "emote");
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await _tap(tester, find.text("emote0"));

      await _tap(tester, find.byTooltip("Close search"));
      expect(find.text("Seems empty here…"), findsNothing);
      expect(find.byType(EmoteTile), findsOneWidget);
    });
  });

  testWidgets('Pack screen matches the pack once it is saved or cleared', (
    WidgetTester tester,
  ) async {
    _setScreenSize(tester, const Size(412, 800));
    await _withFeed(() async {
      await _pumpApp(tester);
      await _tap(tester, find.byTooltip("Your pack"));
      await _tap(tester, find.byTooltip("Search"));
      await tester.enterText(find.byType(TextField), "emote");
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await _tap(tester, find.text("emote0"));
      await _tap(tester, find.text("emote1"));
      await _tap(tester, find.text("emote0"));
      await _tap(tester, find.textContaining("Save pack"));
      await _tap(tester, find.byTooltip("Close search"));
      expect(find.text("emote0"), findsNothing);
      expect(find.text("emote1"), findsOneWidget);

      // Unselected while editing, so it can still be picked again
      await _tap(tester, find.text("emote1"));
      expect(find.text("emote1"), findsOneWidget);

      final context = tester.element(find.byType(FloatingBar));
      await Provider.of<Pack>(context, listen: false).clear();
      await tester.pump();
      expect(find.text("Seems empty here…"), findsOneWidget);
    });
  });

  testWidgets('Another pack only lists its own and the picked emotes', (
    WidgetTester tester,
  ) async {
    Emote emote(String id) =>
        Emote.fromJson({"id": id, "code": "saved$id", "imageType": "png"});
    final repository = MemoryPackRepository()
      ..packs = [
        SavedPack.first([emote("a"), emote("b")]),
        SavedPack(id: "hype", name: "Hype", emotes: [emote("c")]),
      ];
    await _withFeed(() async {
      await _pumpApp(tester, packRepository: repository);
      await _tap(tester, find.text("emote0"));
      await _tap(tester, find.byTooltip("Your pack"));
      expect(_tiles(tester), hasLength(3));
      await _tap(tester, find.text("Hype"));
      expect(_tiles(tester).map((tile) => tile.emote.code), [
        "savedc",
        "emote0",
      ]);
    });
  });

  for (final status in [200, 500]) {
    testWidgets(
      'Clearing search ignores its pending response, status: $status',
      (WidgetTester tester) async {
        await _withPendingRequest(_sevenTvPath, (response) async {
          await _pumpApp(tester);
          await _tap(tester, find.byTooltip("Search"));
          await tester.enterText(find.byType(TextField), "emote");
          await tester.pump(const Duration(seconds: 1));
          expect(find.byType(CircularProgressIndicator), findsOneWidget);

          await _tap(tester, find.byTooltip("Clear"));
          response.complete(http.Response(_feed, status));
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          expect(find.byType(EmoteTile), findsNothing);
          expect(find.byType(ErrorCard), findsNothing);
          expect(find.byType(CircularProgressIndicator), findsNothing);
        });
      },
    );
  }

  for (final size in [
    const Size(360, 640),
    const Size(412, 800),
    const Size(800, 360),
  ]) {
    testWidgets('A failed feed can be refreshed at $size', (
      WidgetTester tester,
    ) async {
      _setScreenSize(tester, size);
      final reporter = MemoryErrorReporter();
      final responses = [
        http.Response("secret body", 500),
        http.Response(_feed, 200),
      ];
      final refreshed = Completer<void>();
      await http.runWithClient(
        () async {
          await _pumpApp(tester, errorReporter: reporter);
          expect(find.byType(ErrorCard), findsOneWidget);
          expect(find.textContaining("secret"), findsNothing);
          expect(tester.takeException(), isNull);
          final report = reporter.reports.single;
          expect(report.error, isA<FetchEmotesException>());
          expect(report.fatal, isFalse);

          await tester.ensureVisible(find.text("Refresh"));
          await tester.pump();
          await _tap(tester, find.text("Refresh"));
          expect(find.byType(ErrorCard), findsNothing);
          expect(find.byType(CircularProgressIndicator), findsOneWidget);

          refreshed.complete();
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          expect(find.byType(EmoteTile), findsWidgets);
          expect(find.byType(CircularProgressIndicator), findsNothing);
          expect(reporter.reports, hasLength(1));
        },
        () => MockClient((request) async {
          final response = responses.removeAt(0);
          if (responses.isEmpty) await refreshed.future;
          return response;
        }),
      );
    });
  }

  testWidgets('Being offline is not reported', (WidgetTester tester) async {
    final reporter = MemoryErrorReporter();
    await http.runWithClient(() async {
      await _pumpApp(tester, errorReporter: reporter);
      expect(find.byType(NetworkCard), findsOneWidget);
      expect(reporter.reports, isEmpty);
    }, () => MockClient((_) async => throw const SocketException("offline")));
  });

  testWidgets('Clearing a failed search removes its error', (
    WidgetTester tester,
  ) async {
    await _withPendingRequest(_sevenTvPath, (response) async {
      await _pumpApp(tester);
      await _tap(tester, find.byTooltip("Search"));
      await tester.enterText(find.byType(TextField), "emote");
      await tester.pump(const Duration(seconds: 1));
      response.complete(http.Response("", 500));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(ErrorCard), findsOneWidget);

      await _tap(tester, find.byTooltip("Clear"));
      expect(find.byType(ErrorCard), findsNothing);
    });
  });

  Future<void> search(WidgetTester tester, String query) async {
    await _tap(tester, find.byTooltip("Search"));
    await tester.enterText(find.byType(TextField), query);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('Search shows streamers above the emotes', (
    WidgetTester tester,
  ) async {
    await _withFeed(() async {
      await _pumpApp(tester);
      await _tap(tester, find.byTooltip("Search"));
      await tester.enterText(find.byType(TextField), "emote");
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(
        tester.getBottomLeft(find.text("xQc")).dy,
        lessThan(tester.getTopLeft(find.byType(EmoteTile).first).dy),
      );
    });
  });

  testWidgets('Short names can be searched', (WidgetTester tester) async {
    await _withFeed(() async {
      await _pumpApp(tester);
      await search(tester, "EZ");
      expect(find.byType(EmoteTile), findsWidgets);
    });
  });

  for (final size in [
    const Size(320, 640),
    const Size(412, 800),
    const Size(800, 360),
  ]) {
    testWidgets('Search shows where emotes come from at $size', (
      WidgetTester tester,
    ) async {
      _setScreenSize(tester, size);
      await http.runWithClient(
        () async {
          await _pumpApp(tester);
          await search(tester, "sad");
          expect(find.byType(EmoteTile), findsNWidgets(2));
          expect(find.byType(ProviderMark), findsNWidgets(2));
          expect(tester.takeException(), isNull);

          await tester.longPress(find.text("peepoSad"));
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          final details = find.byType(EmoteDetails);
          expect(
            find.descendant(of: details, matching: find.text("From 7TV")),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          expect(await tester.binding.handlePopRoute(), isTrue);
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          expect(details, findsNothing);

          // BTTV's own lists don't need it
          await _tap(tester, find.byTooltip("Close search"));
          expect(find.byType(EmoteTile), findsWidgets);
          expect(find.byType(ProviderMark), findsNothing);
        },
        () => MockClient(
          (request) async => switch (request.url.host) {
            "7tv.io" => sevenTvAnswer([
              (id: "1", name: "peepoSad", animated: false),
              (id: "2", name: "PepeHands", animated: false),
            ]),
            _ => http.Response(_feed, 200),
          },
        ),
      );
    });
  }

  testWidgets('Switching feeds ignores the pending response of the old one', (
    WidgetTester tester,
  ) async {
    await _withPendingRequest("/top", (response) async {
      await _pumpApp(tester);
      await _tap(tester, find.text("Trending"));

      response.complete(http.Response(_feed, 200));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(EmoteTile), findsNothing);
    });
  });

  testWidgets('Selecting an emote only rebuilds its tile', (
    WidgetTester tester,
  ) async {
    _setScreenSize(tester, const Size(412, 800));
    await _withFeed(() async {
      await _pumpApp(tester);
      final initial = _tiles(tester);
      expect(initial.length, greaterThan(1));

      for (final code in ["emote0", "emote1", "emote0"]) {
        final before = _tiles(tester);
        await _tap(tester, find.text(code));
        expect(_tiles(tester), hasLength(before.length));
        expect(_rebuiltTiles(tester, before), 1);
      }
      expect(
        tester.widget<EmoteTile>(find.byType(EmoteTile).at(1)).selected,
        isTrue,
      );
    });
  });

  testWidgets('Selecting an emote in the pack only rebuilds its tile', (
    WidgetTester tester,
  ) async {
    _setScreenSize(tester, const Size(412, 800));
    await _withFeed(() async {
      await _pumpApp(tester);
      for (var i = 0; i < 10; i++) {
        await _tap(tester, find.text("emote$i"));
      }
      await _tap(tester, find.byTooltip("Your pack"));
      expect(_tiles(tester), hasLength(10));

      for (var tap = 0; tap < 2; tap++) {
        final before = _tiles(tester);
        await _tap(tester, find.text("emote3"));
        expect(_tiles(tester), hasLength(10));
        expect(_rebuiltTiles(tester, before), 1);
      }
    });
  });

  for (final size in [
    const Size(360, 640),
    const Size(412, 800),
    const Size(800, 360),
  ]) {
    testWidgets('A failed save keeps the selection to retry at $size', (
      WidgetTester tester,
    ) async {
      _setScreenSize(tester, size);
      final repository = MemoryPackRepository()..failSaves = true;
      final reporter = MemoryErrorReporter();
      await _withFeed(() async {
        await _pumpApp(
          tester,
          packRepository: repository,
          errorReporter: reporter,
        );
        await _tap(tester, find.text("emote0"));
        await _tap(tester, find.textContaining("Save pack"));
        expect(find.text("Couldn't save your pack"), findsOneWidget);
        expect(find.textContaining("Save pack"), findsOneWidget);
        expect(reporter.reports.single.fatal, isFalse);

        await _tap(tester, find.byTooltip("Your pack"));
        expect(find.byType(EmoteTile), findsOneWidget);

        repository.failSaves = false;
        await _tap(tester, find.text("Retry"));
        expect(repository.saved.single.code, "emote0");
        expect(find.textContaining("Save pack"), findsNothing);
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('Settings button follows the scroll position', (
    WidgetTester tester,
  ) async {
    _setScreenSize(tester, const Size(412, 800));
    await _withFeed(() async {
      await _pumpApp(tester);
      final height = _settingsButtonHeight(tester);
      expect(height, greaterThan(0));

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await tester.pump();
      expect(_settingsButtonHeight(tester), 0);

      // Same feed, still scrolled down
      await tester.tap(find.text("Top"));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(_settingsButtonHeight(tester), 0);

      // The empty pack starts at the top
      await tester.tap(find.byTooltip("Your pack"));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(_settingsButtonHeight(tester), height);
    });
  });

  testWidgets('Controllers and animations are disposed', (
    WidgetTester tester,
  ) async {
    final undisposed = <Object>{};
    void onObjectEvent(ObjectEvent event) {
      final object = event.object;
      if (object is! TextEditingController &&
          object is! ScrollController &&
          object is! CurvedAnimation) {
        return;
      }
      if (event is ObjectCreated) undisposed.add(object);
      if (event is ObjectDisposed) undisposed.remove(object);
    }

    FlutterMemoryAllocations.instance.addListener(onObjectEvent);
    addTearDown(
      () => FlutterMemoryAllocations.instance.removeListener(onObjectEvent),
    );

    await _withFeed(() async {
      await _pumpApp(tester);
      await _tap(tester, find.byTooltip("Search"));
      await _tap(tester, find.byTooltip("Close search"));
      await _tap(tester, find.byTooltip("Settings"));
      await _tap(tester, find.text("Set up the keyboard"));
      await _tap(tester, find.byTooltip("Close"));
      await _tap(tester, find.byTooltip("Back"));
      await tester.pumpWidget(const SizedBox());
      expect(undisposed, isEmpty);
    });
  });

  testWidgets('Empty pack fits in landscape', (WidgetTester tester) async {
    _setScreenSize(tester, const Size(800, 360));
    await _withFeed(() async {
      await _pumpApp(tester);
      await tester.tap(find.byTooltip("Your pack"));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text("Seems empty here…"), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('Screens are named for analytics and Back returns from them', (
    WidgetTester tester,
  ) async {
    String? routeName(Type screen) =>
        ModalRoute.of(tester.element(find.byType(screen)))?.settings.name;

    await _withFeed(() async {
      await _pumpApp(tester);
      expect(routeName(HomeScreen), "/");

      await _tap(tester, find.byTooltip("Settings"));
      expect(routeName(SettingsScreen), "/settings");
      expect(find.byType(HomeScreen), findsOneWidget);

      await _tap(tester, find.text("Set up the keyboard"));
      expect(routeName(SetupScreen), "/setup");

      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SetupScreen), findsNothing);
      expect(find.byType(SettingsScreen), findsOneWidget);

      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SettingsScreen), findsNothing);
      expect(find.byType(FloatingBar), findsOneWidget);
    });
  });
}
