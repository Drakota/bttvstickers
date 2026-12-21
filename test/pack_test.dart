import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes/memory_pack_repository.dart';

Emote _emote(String id) =>
    Emote.fromJson({"id": id, "code": "emote$id", "imageType": "png"});

Future<Pack> _loadPack(MemoryPackRepository repository) async {
  final pack = Pack(repository);
  await pack.load();
  return pack;
}

void main() {
  test('An empty pack has nothing to clear', () async {
    final pack = await _loadPack(MemoryPackRepository());
    expect(pack.added, isEmpty);
    expect(pack.canClear, isFalse);
  });

  test('A saved pack can be cleared while it is being edited', () async {
    final repository = MemoryPackRepository([_emote("1"), _emote("2")]);
    final pack = await _loadPack(repository);
    expect(pack.canClear, isTrue);

    // The other sticker moves back to the selection
    pack.toggleSelection(_emote("1"));
    expect(pack.added, isEmpty);
    expect(pack.canClear, isTrue);

    // Nothing left in memory, but the saved pack still has both
    pack.toggleSelection(_emote("2"));
    expect(pack.selected, isEmpty);
    expect(pack.canClear, isTrue);
    expect(repository.saved, hasLength(2));

    await pack.clear();
    expect(pack.canClear, isFalse);
    expect(repository.saved, isEmpty);
  });

  test('Tapping a saved emote keeps the order of the rest', () async {
    final repository = MemoryPackRepository([
      _emote("1"),
      _emote("2"),
      _emote("3"),
    ]);
    final pack = await _loadPack(repository);

    final two = _emote("2");
    pack.toggleSelection(two);
    expect(pack.added, isEmpty);
    expect(pack.selected.map((e) => e.id), ["1", "3"]);

    pack.toggleSelection(two);
    await pack.seal();
    expect(pack.added.map((e) => e.id), ["1", "3", "2"]);
    expect(pack.selected, isEmpty);
    expect(repository.saved.map((e) => e.id), ["1", "3", "2"]);
  });

  test('A pack can be cleared after saving it', () async {
    final repository = MemoryPackRepository();
    final pack = await _loadPack(repository);
    pack.toggleSelection(_emote("1"));
    await pack.seal();
    expect(pack.canClear, isTrue);
    expect(repository.saved.map((e) => e.id), ["1"]);
  });

  test('Selecting emotes saves nothing until the pack is saved', () async {
    final repository = MemoryPackRepository([_emote("1")]);
    final pack = await _loadPack(repository);
    pack.toggleSelection(_emote("2"));
    expect(repository.saved.map((e) => e.id), ["1"]);
  });

  test('Loading tells listeners about the saved pack', () async {
    final pack = Pack(MemoryPackRepository([_emote("1")]));
    var notified = false;
    pack.addListener(() => notified = true);
    await pack.load();
    expect(notified, isTrue);
    expect(pack.added.map((e) => e.id), ["1"]);
  });
}
