import 'dart:io';

import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/emote_provider.dart';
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

  test('Emotes of two providers can share an id', () async {
    final repository = MemoryPackRepository([_emote("1")]);
    final pack = await _loadPack(repository);
    final ffz = Emote(
      provider: EmoteProvider.ffz,
      id: "1",
      code: "ffz1",
      imageType: "png",
      imageUrl: "https://example.com/1",
    );
    expect(pack.isEmoteAdded(ffz), isFalse);
    pack.toggleSelection(ffz);
    await pack.seal();
    expect(repository.saved.map((e) => e.code), ["emote1", "ffz1"]);
  });

  test('A failed clear keeps the pack', () async {
    final repository = MemoryPackRepository([_emote("1")])..failSaves = true;
    final pack = await _loadPack(repository);
    await expectLater(pack.clear(), throwsA(isA<FileSystemException>()));
    expect(pack.added.map((e) => e.id), ["1"]);
    expect(pack.canClear, isTrue);

    repository.failSaves = false;
    await pack.clear();
    expect(pack.added, isEmpty);
    expect(pack.canClear, isFalse);
    expect(repository.saved, isEmpty);
  });

  test('A failed save keeps the selection to save again', () async {
    final repository = MemoryPackRepository([_emote("1")])..failSaves = true;
    final pack = await _loadPack(repository);
    pack.toggleSelection(_emote("2"));
    await expectLater(pack.seal(), throwsA(isA<FileSystemException>()));
    expect(pack.added.map((e) => e.id), ["1"]);
    expect(pack.selected.map((e) => e.id), ["2"]);
    expect(pack.isEditing, isTrue);

    repository.failSaves = false;
    await pack.seal();
    expect(pack.added.map((e) => e.id), ["1", "2"]);
    expect(pack.selected, isEmpty);
    expect(pack.isEditing, isFalse);
    expect(repository.saved.map((e) => e.id), ["1", "2"]);
  });

  test('Emotes tapped during a save apply after it', () async {
    final repository = MemoryPackRepository();
    final pack = await _loadPack(repository);
    pack.toggleSelection(_emote("1"));
    pack.toggleSelection(_emote("2"));
    final save = pack.seal();
    pack.toggleSelection(_emote("3"));
    pack.toggleSelection(_emote("1"));
    await save;
    await pumpEventQueue();
    expect(repository.saved.map((e) => e.id), ["1", "2"]);
    expect(pack.isEditing, isTrue);
    expect(pack.selected.map((e) => e.id), ["3", "2"]);
  });

  test('Emotes tapped during a failed save are kept', () async {
    final repository = MemoryPackRepository()..failSaves = true;
    final pack = await _loadPack(repository);
    pack.toggleSelection(_emote("1"));
    final save = pack.seal();
    pack.toggleSelection(_emote("2"));
    await expectLater(save, throwsA(isA<FileSystemException>()));
    await pumpEventQueue();
    expect(pack.selected.map((e) => e.id), ["1", "2"]);
  });

  test('Retrying a save with nothing left selected keeps the pack', () async {
    final repository = MemoryPackRepository([_emote("1"), _emote("2")]);
    final pack = await _loadPack(repository);
    pack.toggleSelection(_emote("1"));
    pack.toggleSelection(_emote("2"));
    await pack.seal();
    expect(repository.saved, hasLength(2));
  });
}
