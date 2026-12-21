import 'dart:async';

import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _emoteJson(String id) => {
  "id": id,
  "code": "emote$id",
  "imageType": "png",
};

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Never resolves, so packs only load what the test gives them and
    // nothing is written to disk
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) => Completer<String>().future,
        );
  });

  test('An empty pack has nothing to clear', () {
    expect(Pack().canClear, isFalse);
  });

  test('A saved pack can be cleared while it is being edited', () async {
    final pack = Pack();
    await pack.fromJson(
      Future.value({
        "emotes": [_emoteJson("1"), _emoteJson("2")],
      }),
    );
    expect(pack.canClear, isTrue);

    // The other sticker moves back to the selection
    pack.toggleSelection(Emote.fromJson(_emoteJson("1")));
    expect(pack.added, isEmpty);
    expect(pack.canClear, isTrue);

    // Nothing left in memory, but the saved pack still has both
    pack.toggleSelection(Emote.fromJson(_emoteJson("2")));
    expect(pack.selected, isEmpty);
    expect(pack.canClear, isTrue);

    pack.clear();
    expect(pack.canClear, isFalse);
  });

  test('Tapping a saved emote keeps the order of the rest', () async {
    final pack = Pack();
    await pack.fromJson(
      Future.value({
        "emotes": [_emoteJson("1"), _emoteJson("2"), _emoteJson("3")],
      }),
    );

    final two = Emote.fromJson(_emoteJson("2"));
    pack.toggleSelection(two);
    expect(pack.added, isEmpty);
    expect(pack.selected.map((e) => e.id), ["1", "3"]);

    pack.toggleSelection(two);
    pack.seal();
    expect(pack.added.map((e) => e.id), ["1", "3", "2"]);
    expect(pack.selected, isEmpty);
  });

  test('A pack can be cleared after saving it', () {
    final pack = Pack();
    pack.toggleSelection(Emote.fromJson(_emoteJson("1")));
    pack.seal();
    expect(pack.canClear, isTrue);
  });
}
