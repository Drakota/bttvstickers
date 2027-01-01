import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/settings.dart';
import 'package:bttvstickers/widgets/animated_badge.dart';
import 'package:bttvstickers/widgets/pack_emote_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'fakes/memory_pack_repository.dart';
import 'fakes/memory_settings_repository.dart';

// Two frames of 100 ms, red then blue, looping
final _gif = base64Decode(
  'R0lGODlhAgACAIEAAP8AAAAAAAAAAAAAACH/C05FVFNDQVBFMi4wAwEAAAAh+QQACgAAACwA'
  'AAAAAgACAAAIBgABCAQQEAAh+QQBCgABACwAAAAAAgACAIEAAP8AAAAAAAAAAAAIBgABCAQQ'
  'EAA7',
);

const _placeholderColor = 0;

class _GifHttpClient extends Fake implements HttpClient {
  @override
  set autoUncompress(bool value) {}

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _GifRequest();
}

class _GifRequest extends Fake implements HttpClientRequest {
  @override
  Future<HttpClientResponse> close() async => _GifResponse();
}

class _GifResponse extends Fake implements HttpClientResponse {
  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => _gif.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream.value(_gif).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );
}

Emote _emote(String imageType) =>
    Emote.fromJson({"id": "1", "code": "catJAM", "imageType": imageType});

Future<Settings> _pumpTile(
  WidgetTester tester, {
  required String imageType,
  required bool paused,
}) async {
  imageCache.clear();
  final settings = Settings(
    MemorySettingsRepository()..pauseAnimations = paused,
  );
  await settings.load();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (context) => Pack(MemoryPackRepository()),
        ),
      ],
      child: MaterialApp(
        home: Center(
          child: SizedBox.square(
            dimension: 100.0,
            child: PackEmoteTile(emote: _emote(imageType)),
          ),
        ),
      ),
    ),
  );
  return settings;
}

// The emote is the last image of the tile, after the placeholder
RawImage _shownImage(WidgetTester tester) =>
    tester.widgetList<RawImage>(find.byType(RawImage)).last;

// Returns how many different frames were shown while the time passed
Future<int> _framesShown(WidgetTester tester) async {
  final colors = <int>{};
  for (var i = 0; i < 20; i++) {
    // Frames are decoded outside of the fake time of the tests
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 60));
    final image = _shownImage(tester).image?.clone();
    if (image == null) continue;
    final pixels = await tester.runAsync(
      () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
    );
    image.dispose();
    final color = pixels!.getUint32(0);
    if (color != _placeholderColor) colors.add(color);
  }
  return colors.length;
}

void main() {
  setUp(() {
    debugNetworkImageHttpClientProvider = _GifHttpClient.new;
  });

  tearDown(() => debugNetworkImageHttpClientProvider = null);

  testWidgets('Animated emotes play until they are paused', (tester) async {
    final settings = await _pumpTile(tester, imageType: 'gif', paused: false);
    expect(await _framesShown(tester), 2);
    expect(find.byType(AnimatedBadge), findsNothing);

    await settings.setPauseAnimations(true);
    await tester.pump();
    expect(await _framesShown(tester), 1);
    expect(find.byType(AnimatedBadge), findsOneWidget);

    await settings.setPauseAnimations(false);
    await tester.pump();
    expect(await _framesShown(tester), 2);
    expect(find.byType(AnimatedBadge), findsNothing);
    debugNetworkImageHttpClientProvider = null;
  });

  testWidgets('An emote loaded while paused still fades in', (tester) async {
    await _pumpTile(tester, imageType: 'gif', paused: true);
    expect(await _framesShown(tester), 1);
    expect(_shownImage(tester).opacity?.value ?? 1.0, 1.0);
    debugNetworkImageHttpClientProvider = null;
  });

  testWidgets('A still emote has no badge while paused', (tester) async {
    await _pumpTile(tester, imageType: 'png', paused: true);
    expect(find.byType(AnimatedBadge), findsNothing);
    debugNetworkImageHttpClientProvider = null;
  });
}
