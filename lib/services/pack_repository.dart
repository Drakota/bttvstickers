import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/utils/json_file.dart';
import 'package:flutter/foundation.dart';

/// Where the emotes of the saved pack are kept.
abstract interface class PackRepository {
  Future<List<Emote>> load();

  Future<void> save(Iterable<Emote> emotes);
}

/// Keeps the pack in pack.json, which the keyboard also reads, so its shape
/// must stay the same for packs people already saved.
class FilePackRepository implements PackRepository {
  FilePackRepository({JsonFile? file})
    : _file = file ?? JsonFile(kPackFileName);

  final JsonFile _file;

  @override
  Future<List<Emote>> load() async {
    final emotes = (await _file.read())['emotes'];
    if (emotes is! List<dynamic>) return [];
    final saved = <Emote>[];
    for (final json in emotes) {
      // Skips a damaged entry rather than losing the whole pack
      try {
        saved.add(Emote.fromJson(json as Map<String, dynamic>));
      } on TypeError {
        debugPrint('Ignoring a saved emote that can\'t be read: $json');
      }
    }
    return saved;
  }

  @override
  Future<void> save(Iterable<Emote> emotes) =>
      _file.write({'emotes': emotes.map((e) => e.toJson()).toList()});
}
