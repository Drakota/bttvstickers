import 'dart:convert';
import 'dart:io';

import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/services/pack_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Written by 2.2.0, exactly as jsonEncode saved it, so packs people already have
// keep loading
const _oldPack =
    '{"emotes":['
    '{"id":"5ada077451d4120ea3918426","code":"monkaS","imageType":"png",'
    '"imageUrl":"https://cdn.betterttv.net/emote/5ada077451d4120ea3918426/3x.png"},'
    '{"id":"566ca04265dbbdab32ec054a","code":"catJAM","imageType":"gif",'
    '"imageUrl":"https://cdn.betterttv.net/emote/566ca04265dbbdab32ec054a/3x.gif"},'
    '{"id":"55028cd2135896936880fdd7","code":"OMEGALUL","imageType":"png",'
    '"imageUrl":"https://cdn.betterttv.net/emote/55028cd2135896936880fdd7/3x.png"}'
    ']}';

const _savedEmotes =
    '[{"provider":"bttv","id":"5ada077451d4120ea3918426","code":"monkaS","imageType":"png",'
    '"imageUrl":"https://cdn.betterttv.net/emote/5ada077451d4120ea3918426/3x.png"},'
    '{"provider":"bttv","id":"566ca04265dbbdab32ec054a","code":"catJAM","imageType":"gif",'
    '"imageUrl":"https://cdn.betterttv.net/emote/566ca04265dbbdab32ec054a/3x.gif"},'
    '{"provider":"bttv","id":"55028cd2135896936880fdd7","code":"OMEGALUL","imageType":"png",'
    '"imageUrl":"https://cdn.betterttv.net/emote/55028cd2135896936880fdd7/3x.png"}]';

// A 7TV and an FFZ emote, and a second pack
const _otherPack =
    '{"id":"other","name":"Other","emotes":['
    '{"provider":"7tv","id":"01F6MQ33FG000FFJ97ZB8MWV52","code":"PepePls","imageType":"webp",'
    '"imageUrl":"https://cdn.7tv.app/emote/01F6MQ33FG000FFJ97ZB8MWV52/3x.webp"},'
    '{"provider":"ffz","id":"128054","code":"OMEGALUL","imageType":"png",'
    '"imageUrl":"https://cdn.frankerfacez.com/emote/128054/4"}]}';

const _firstPack = '{"id":"first","name":"Your pack","emotes":$_savedEmotes}';
const _savedPack = '{"packs":[$_firstPack]}';
const _savedPacks = '{"packs":[$_firstPack,$_otherPack]}';
const _clearedPack =
    '{"packs":[{"id":"first","name":"Your pack","emotes":[]}]}';

// The first pack, as it's written to pack.json with these emotes
String _packWith(List<dynamic> emotes) => jsonEncode({
  'packs': [
    {'id': 'first', 'name': 'Your pack', 'emotes': emotes},
  ],
});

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

  test('A pack saved by 2.2.0 becomes the first pack', () async {
    await packFile.writeAsString(_oldPack);
    final pack = await _loadPack();
    expect(pack.added.map((e) => e.code), ["monkaS", "catJAM", "OMEGALUL"]);
    // Left as it was until the next save
    expect(await packFile.readAsString(), _oldPack);

    await pack.seal();
    expect(await packFile.readAsString(), _savedPack);
  });

  test('A pack cleared in 2.2.0 loads empty', () async {
    await packFile.writeAsString('{"emotes":[]}');
    final pack = await _loadPack();
    expect(pack.added, isEmpty);
    expect(pack.canClear, isFalse);
  });

  test('The other packs and their emotes stay the same', () async {
    await packFile.writeAsString(_savedPacks);
    final pack = await _loadPack();
    expect(pack.added, hasLength(3));
    await pack.seal();
    expect(await packFile.readAsString(), _savedPacks);
    await pack.clear();
    expect(
      await packFile.readAsString(),
      _savedPacks.replaceFirst(_savedEmotes, '[]'),
    );
  });

  test('Only a missing file counts as never saved', () async {
    expect(await FilePackRepository().load(), isNotNull);
    await packFile.writeAsString('');
    expect(await FilePackRepository().load(), hasLength(1));
    await packFile.delete();
    expect(await FilePackRepository().load(), isNull);
  });

  test('An edited pack is saved in the same format', () async {
    final pack = await _loadPack();
    final monkaS = pack.added.first;
    // Moves the rest of the pack to the selection, then puts it back last
    pack.toggleSelection(monkaS);
    pack.toggleSelection(monkaS);
    await pack.seal();

    final emotes = jsonDecode(_savedEmotes) as List<dynamic>;
    emotes.add(emotes.removeAt(0));
    expect(await packFile.readAsString(), _packWith(emotes));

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

    final emotes = jsonDecode(_savedEmotes) as List<dynamic>;
    expect(
      await packFile.readAsString(),
      _packWith([...emotes, pogChamp.toJson()]),
    );
  });

  test('A cleared pack stays, without its emotes', () async {
    final pack = await _loadPack();
    await pack.clear();
    expect(await packFile.readAsString(), _clearedPack);
    expect((await _loadPack()).added, isEmpty);
  });

  test('Without a saved pack, the starter pack is saved', () async {
    await packFile.delete();
    final codes = (await _loadPack()).added.map((e) => e.code).toList();
    expect(codes, isNotEmpty);
    final saved = await FilePackRepository().load();
    expect(saved!.single.emotes.map((e) => e.code), codes);
  });

  test('The starter pack does not come back once cleared', () async {
    await packFile.delete();
    await (await _loadPack()).clear();
    expect((await _loadPack()).added, isEmpty);
  });

  // Earlier versions could leave a cut off file when closed mid save
  for (final damaged in [
    '',
    '{"emotes":[{"id":"5ada0',
    '[]',
    '{"emotes":3}',
    '{"packs":3}',
    '{"packs":[]}',
    '{"packs":[3,{"name":"No id"}]}',
  ]) {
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
          _packWith([_pogChamp().toJson()]),
        );
      },
    );
  }

  test('A damaged emote is skipped, the rest still load', () async {
    final emotes = jsonDecode(_savedEmotes) as List<dynamic>;
    emotes.insert(1, {"id": "missing-code", "imageType": "png"});
    emotes.insert(2, "not an emote");
    emotes.insert(3, {...emotes.first as Map, "provider": "unknown"});
    await packFile.writeAsString(_packWith(emotes));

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
