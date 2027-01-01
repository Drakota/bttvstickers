import 'dart:async';
import 'dart:io';

import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/settings.dart';
import 'package:bttvstickers/themes/dark_theme.dart';
import 'package:bttvstickers/widgets/emote_grid.dart';
import 'package:bttvstickers/widgets/emote_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'fakes/memory_pack_repository.dart';
import 'fakes/memory_settings_repository.dart';

// Emote images never finish loading, so tests don't depend on the network
class _PendingHttpClient extends Fake implements HttpClient {
  @override
  set autoUncompress(bool value) {}

  @override
  Future<HttpClientRequest> getUrl(Uri url) =>
      Completer<HttpClientRequest>().future;
}

class _PendingHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _PendingHttpClient();
}

final _emotes = [
  for (var i = 0; i < 40; i++)
    Emote(
      id: "$i",
      code: "monkaS$i",
      imageType: "png",
      imageUrl: "https://example.com/$i.png",
    ),
];

int _columns(WidgetTester tester) => tester
    .widgetList(find.byType(EmoteTile))
    .map((tile) => tester.getTopLeft(find.byWidget(tile)).dy)
    .where((top) => top == tester.getTopLeft(find.byType(EmoteTile).first).dy)
    .length;

void main() {
  setUpAll(() => HttpOverrides.global = _PendingHttpOverrides());

  const columnsBySize = [
    (Size(320, 640), 3),
    (Size(360, 740), 4),
    (Size(390, 844), 4),
    (Size(412, 915), 4),
    (Size(430, 932), 4),
    (Size(640, 360), 6),
    (Size(740, 360), 7),
    (Size(915, 412), 9),
    (Size(800, 1280), 8),
  ];

  for (final (size, columns) in columnsBySize) {
    for (final selected in [false, true]) {
      testWidgets('$columns columns at $size, selected: $selected', (
        WidgetTester tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final pack = Pack(MemoryPackRepository());
        if (selected) _emotes.take(columns + 1).forEach(pack.toggleSelection);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: pack),
              ChangeNotifierProvider(
                create: (context) => Settings(MemorySettingsRepository()),
              ),
            ],
            child: MaterialApp(
              theme: buildDarkTheme(),
              home: Scaffold(
                body: CustomScrollView(
                  slivers: [EmoteGrid(emotes: _emotes, bottomPadding: 0.0)],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));

        expect(tester.takeException(), isNull);
        expect(_columns(tester), columns);
      });
    }
  }
}
