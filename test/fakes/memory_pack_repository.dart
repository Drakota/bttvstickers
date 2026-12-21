import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/services/pack_repository.dart';

/// Keeps the pack in memory, so tests never touch the disk.
class MemoryPackRepository implements PackRepository {
  MemoryPackRepository([List<Emote> saved = const []]) : saved = List.of(saved);

  List<Emote> saved;

  @override
  Future<List<Emote>> load() async => List.of(saved);

  @override
  Future<void> save(Iterable<Emote> emotes) async => saved = List.of(emotes);
}
