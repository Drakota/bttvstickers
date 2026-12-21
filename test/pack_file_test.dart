import 'dart:convert';
import 'dart:io';

import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/services/pack_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Written by the Play Store version, exactly as jsonEncode saved it, so packs
// people already have keep loading
const _savedPack =
    '{"emotes":['
    '{"id":"5ada077451d4120ea3918426","code":"monkaS","imageType":"png",'
    '"imageUrl":"https://cdn.betterttv.net/emote/5ada077451d4120ea3918426/3x.png"},'
    '{"id":"566ca04265dbbdab32ec054a","code":"catJAM","imageType":"gif",'
    '"imageUrl":"https://cdn.betterttv.net/emote/566ca04265dbbdab32ec054a/3x.gif"},'
    '{"id":"55028cd2135896936880fdd7","code":"OMEGALUL","imageType":"png",'
    '"imageUrl":"https://cdn.betterttv.net/emote/55028cd2135896936880fdd7/3x.png"}'
    ']}';

// What the Play Store version saves after the pack is cleared
const _clearedPack = '{"emotes":[]}';

Future<Pack> _loadPack() async {
  final pack = Pack(FilePackRepository());
  await pack.load();
  return pack;
}

Emote _pogChamp() => Emote.fromJson({
  "id": "5f1b0186cf6d2144653d2970",
  "code": "PogChamp",
  "imageType": "png",
});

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
  });

  test('Saving an unchanged pack writes the same bytes', () async {
    final pack = await _loadPack();
    await pack.seal();
    expect(await packFile.readAsString(), _savedPack);
  });

  test('An edited pack is saved in the same format', () async {
    final pack = await _loadPack();
    final monkaS = pack.added.first;
    // Moves the rest of the pack to the selection, then puts it back last
    pack.toggleSelection(monkaS);
    pack.toggleSelection(monkaS);
    await pack.seal();

    final saved = jsonDecode(_savedPack) as Map<String, dynamic>;
    final emotes = (saved['emotes'] as List<dynamic>).toList();
    emotes.add(emotes.removeAt(0));
    expect(await packFile.readAsString(), jsonEncode({'emotes': emotes}));

    // And it loads back the same
    final reloaded = await _loadPack();
    expect(reloaded.added.map((e) => e.toJson()), emotes);
  });

  test('Emotes added to a saved pack go after it', () async {
    final pack = await _loadPack();
    final pogChamp = _pogChamp();
    pack.toggleSelection(pogChamp);
    expect(pack.isEmoteSelected(pogChamp), isTrue);
    expect(pack.isEmoteAdded(pogChamp), isFalse);
    await pack.seal();

    final saved = jsonDecode(_savedPack) as Map<String, dynamic>;
    final expected = jsonEncode({
      'emotes': [...saved['emotes'] as List<dynamic>, pogChamp.toJson()],
    });
    expect(await packFile.readAsString(), expected);
  });

  test('A cleared pack is saved as before', () async {
    final pack = await _loadPack();
    await pack.clear();
    expect(await packFile.readAsString(), _clearedPack);
    expect((await _loadPack()).added, isEmpty);
  });

  test('Without a saved pack, the pack is empty', () async {
    await packFile.delete();
    final pack = await _loadPack();
    expect(pack.added, isEmpty);
    expect(pack.canClear, isFalse);
  });

  // Earlier versions could leave a cut off file when closed mid save
  for (final damaged in ['', '{"emotes":[{"id":"5ada0', '[]', '{"emotes":3}']) {
    test(
      'A damaged pack loads empty and can be saved over: $damaged',
      () async {
        await packFile.writeAsString(damaged);
        final pack = await _loadPack();
        expect(pack.added, isEmpty);

        pack.toggleSelection(_pogChamp());
        await pack.seal();
        expect(
          await packFile.readAsString(),
          jsonEncode({
            'emotes': [_pogChamp().toJson()],
          }),
        );
      },
    );
  }

  test('A damaged emote is skipped, the rest still load', () async {
    final saved = jsonDecode(_savedPack) as Map<String, dynamic>;
    final emotes = (saved['emotes'] as List<dynamic>).toList();
    emotes.insert(1, {"id": "missing-code", "imageType": "png"});
    emotes.insert(2, "not an emote");
    await packFile.writeAsString(jsonEncode({'emotes': emotes}));

    final pack = await _loadPack();
    expect(pack.added.map((e) => e.code), ["monkaS", "catJAM", "OMEGALUL"]);
  });

  test('Saves made back to back land in order', () async {
    final pack = await _loadPack();
    final pogChamp = _pogChamp();
    pack.toggleSelection(pogChamp);
    final added = pack.seal();
    final cleared = pack.clear();
    await (added, cleared).wait;
    expect(await packFile.readAsString(), _clearedPack);
  });

  test('Saving leaves only pack.json behind', () async {
    final pack = await _loadPack();
    await pack.seal();
    final names = documents.listSync().map((e) => e.uri.pathSegments.last);
    expect(names, ['$kPackFileName.json']);
  });

  test('A failed write leaves the saved pack as it was', () async {
    final pack = await _loadPack();
    // A folder in the way of the temporary file makes the write fail
    final blocker = Directory('${packFile.path}.tmp');
    await blocker.create();
    pack.toggleSelection(_pogChamp());
    await expectLater(pack.seal(), throwsA(isA<FileSystemException>()));
    await expectLater(pack.clear(), throwsA(isA<FileSystemException>()));
    expect(await packFile.readAsString(), _savedPack);
    expect(pack.added, hasLength(3));
    expect(pack.isEmoteSelected(_pogChamp()), isTrue);

    await blocker.delete();
    await pack.seal();
    expect((await _loadPack()).added, hasLength(4));
  });
}
