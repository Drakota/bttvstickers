import 'dart:io';

import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/saved_pack.dart';
import 'package:bttvstickers/services/pack_repository.dart';

/// Keeps the packs in memory, so tests never touch the disk.
class MemoryPackRepository implements PackRepository {
  /// Starts with a single pack holding [emotes].
  MemoryPackRepository([List<Emote> emotes = const []])
    : packs = [SavedPack.first(emotes)];

  List<SavedPack> packs;
  bool failSaves = false;

  List<Emote> get saved => packs.first.emotes;

  @override
  Future<List<SavedPack>> load() async => packs;

  @override
  Future<void> save(List<SavedPack> packs) async {
    if (failSaves) throw const FileSystemException("disk full");
    this.packs = packs;
  }
}
