import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Written by the app before the pack kept its emotes in maps, exactly as
// jsonEncode saved it, so packs people already have keep loading
const _savedPack =
    '{"emotes":['
    '{"id":"5ada077451d4120ea3918426","code":"monkaS","imageType":"png",'
    '"imageUrl":"https://cdn.betterttv.net/emote/5ada077451d4120ea3918426/3x.png"},'
    '{"id":"566ca04265dbbdab32ec054a","code":"catJAM","imageType":"gif",'
    '"imageUrl":"https://cdn.betterttv.net/emote/566ca04265dbbdab32ec054a/3x.gif"},'
    '{"id":"55028cd2135896936880fdd7","code":"OMEGALUL","imageType":"png",'
    '"imageUrl":"https://cdn.betterttv.net/emote/55028cd2135896936880fdd7/3x.png"}'
    ']}';

// How often and how long to look for the pack the app writes in the background
const _writePollInterval = Duration(milliseconds: 20);
const _writeTimeout = Duration(seconds: 5);

Future<Pack> _loadPack() async {
  final pack = Pack();
  final loaded = Completer<void>();
  pack.addListener(() {
    if (!loaded.isCompleted) loaded.complete();
  });
  await loaded.future;
  return pack;
}

Future<String> _waitForFile(File file, String expected) async {
  final deadline = DateTime.now().add(_writeTimeout);
  var contents = await file.readAsString();
  while (contents != expected && DateTime.now().isBefore(deadline)) {
    await Future<void>.delayed(_writePollInterval);
    contents = await file.readAsString();
  }
  return contents;
}

void main() {
  late Directory documents;
  late File packFile;

  setUpAll(TestWidgetsFlutterBinding.ensureInitialized);

  setUp(() async {
    documents = await Directory.systemTemp.createTemp('pack_file_test');
    packFile = File('${documents.path}/$kPackFileName.json');
    await packFile.writeAsString(_savedPack);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => documents.path,
        );
  });

  tearDown(() => documents.delete(recursive: true));

  test('A saved pack loads in its saved order', () async {
    final pack = await _loadPack();
    expect(pack.added.map((e) => e.code), ["monkaS", "catJAM", "OMEGALUL"]);
    expect(pack.selected, isEmpty);
    expect(jsonEncode(pack), _savedPack);
  });

  test('An edited pack is saved in the same format', () async {
    final pack = await _loadPack();
    final monkaS = pack.added.first;
    // Moves the rest of the pack to the selection, then puts it back last
    pack.toggleSelection(monkaS);
    pack.toggleSelection(monkaS);
    pack.seal();

    final saved = jsonDecode(_savedPack) as Map<String, dynamic>;
    final emotes = (saved['emotes'] as List<dynamic>).toList();
    emotes.add(emotes.removeAt(0));
    final expected = jsonEncode({'emotes': emotes});
    expect(await _waitForFile(packFile, expected), expected);

    // And it loads back the same
    final reloaded = await _loadPack();
    expect(reloaded.added.map((e) => e.toJson()), emotes);
  });

  test('Emotes added to a saved pack go after it', () async {
    final pack = await _loadPack();
    final pogChamp = Emote.fromJson({
      "id": "5f1b0186cf6d2144653d2970",
      "code": "PogChamp",
      "imageType": "png",
    });
    pack.toggleSelection(pogChamp);
    expect(pack.isEmoteSelected(pogChamp), isTrue);
    expect(pack.isEmoteAdded(pogChamp), isFalse);
    pack.seal();

    final saved = jsonDecode(_savedPack) as Map<String, dynamic>;
    final expected = jsonEncode({
      'emotes': [...saved['emotes'] as List<dynamic>, pogChamp.toJson()],
    });
    expect(await _waitForFile(packFile, expected), expected);
  });
}
