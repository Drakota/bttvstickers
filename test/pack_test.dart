import 'dart:io';

import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/emote_provider.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/saved_pack.dart';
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

  test('Selecting all skips the emotes that are already there', () async {
    final pack = await _loadPack(MemoryPackRepository([_emote("1")]));
    pack.toggleSelection(_emote("2"));
    pack.selectAll([_emote("1"), _emote("2"), _emote("3")]);
    expect(pack.added.map((emote) => emote.id), ["1"]);
    expect(pack.selected.map((emote) => emote.id), ["2", "3"]);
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

  group('With several packs', () {
    late MemoryPackRepository repository;
    late Pack pack;

    List<String> names() => [for (final saved in repository.packs) saved.name];
    List<String> ids(Iterable<Emote> emotes) => [for (final e in emotes) e.id];
    List<String> savedIn(String id) =>
        ids(repository.packs.firstWhere((saved) => saved.id == id).emotes);

    setUp(() async {
      repository = MemoryPackRepository()
        ..packs = [
          SavedPack.first([_emote("1"), _emote("2")]),
          SavedPack(id: "hype", name: "Hype", emotes: [_emote("2")]),
          const SavedPack(id: "sad", name: "Sad", emotes: []),
        ];
      pack = await _loadPack(repository);
    });

    test('The first pack is open at the start', () {
      expect(pack.open.name, "Your pack");
      expect(ids(pack.added), ["1", "2"]);
    });

    test('Saving and clearing only change the open pack', () async {
      pack.openPack("hype");
      pack.toggleSelection(_emote("3"));
      await pack.seal();
      expect(savedIn("hype"), ["2", "3"]);
      expect(savedIn("first"), ["1", "2"]);
      await pack.clear();
      expect(savedIn("hype"), isEmpty);
      expect(savedIn("first"), ["1", "2"]);
      expect(pack.open.id, "hype");
    });

    test('Picked emotes come along to another pack', () {
      pack.toggleSelection(_emote("1"));
      pack.toggleSelection(_emote("3"));
      expect(ids(pack.picked), ["3"]);

      pack.openPack("hype");
      expect(ids(pack.added), ["2"]);
      expect(ids(pack.selected), ["3"]);

      // The removed one wasn't saved, so it's back
      pack.openPack("first");
      expect(ids(pack.added), ["1", "2"]);
      expect(ids(pack.selected), ["3"]);
    });

    test('Picked emotes can be saved to another pack', () async {
      pack.toggleSelection(_emote("3"));
      await pack.saveTo(pack.all[1]);
      expect(savedIn("hype"), ["2", "3"]);
      expect(savedIn("first"), ["1", "2"]);
      expect(pack.open.id, "hype");
      expect(pack.selected, isEmpty);
      expect(pack.isEditing, isFalse);
    });

    test('A failed save to a new pack can be retried', () async {
      pack.toggleSelection(_emote("3"));
      final target = SavedPack.create("New");
      repository.failSaves = true;
      await expectLater(
        pack.saveTo(target),
        throwsA(isA<FileSystemException>()),
      );
      expect(pack.open.id, "first");
      expect(ids(pack.selected), ["3"]);

      repository.failSaves = false;
      await pack.saveTo(target);
      expect(names(), ["Your pack", "Hype", "Sad", "New"]);
      expect(savedIn(target.id), ["3"]);
      expect(pack.open.id, target.id);
    });

    test('Renaming and moving keep the changes being made', () async {
      pack.toggleSelection(_emote("1"));
      await pack.rename("first", "Best");
      await pack.move("first", 2);
      expect(names(), ["Hype", "Sad", "Best"]);
      expect(pack.open.id, "first");
      expect(ids(pack.selected), ["2"]);
      await pack.seal();
      expect(savedIn("first"), ["2"]);
      await pack.move("first", 0);
      expect(names(), ["Best", "Hype", "Sad"]);
    });

    test('Deleting the open pack opens the first one', () async {
      pack.openPack("hype");
      pack.toggleSelection(_emote("3"));
      await pack.delete("hype");
      expect(names(), ["Your pack", "Sad"]);
      expect(pack.open.id, "first");
      expect(ids(pack.selected), ["3"]);

      await pack.delete("sad");
      expect(pack.open.id, "first");
      await pack.delete("first");
      expect(names(), ["Your pack"]);
    });

    test('A pack opened during a save opens after it', () async {
      pack.toggleSelection(_emote("3"));
      final save = pack.seal();
      pack.openPack("sad");
      await save;
      await pumpEventQueue();
      expect(savedIn("first"), ["1", "2", "3"]);
      expect(pack.open.id, "sad");
      expect(pack.selected, isEmpty);
    });
  });
}
