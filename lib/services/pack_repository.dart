import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/saved_pack.dart';
import 'package:bttvstickers/utils/json_file.dart';
import 'package:bttvstickers/utils/read_json_list.dart';

/// Where the saved packs are kept.
abstract interface class PackRepository {
  /// Null when nothing was ever saved. Otherwise there's at least one pack,
  /// which can be empty.
  Future<List<SavedPack>?> load();

  Future<void> save(List<SavedPack> packs);
}

/// Keeps the packs in pack.json, which the keyboard also reads (see
/// PackReader.kt), so its shape must stay the same for packs people already
/// saved:
///
///     {"packs": [{"id", "name", "emotes": [{"provider", "id", ...}]}]}
///
/// Up to 2.2.0 it held a single pack, as {"emotes": [...]}.
class FilePackRepository implements PackRepository {
  FilePackRepository({JsonFile? file})
    : _file = file ?? JsonFile(kPackFileName);

  final JsonFile _file;

  @override
  Future<List<SavedPack>?> load() async {
    final json = await _file.read();
    if (json == null) return null;
    final packs = readJsonList(json['packs'], SavedPack.fromJson);
    if (packs.isNotEmpty) return packs;
    return [SavedPack.first(readJsonList(json['emotes'], Emote.fromJson))];
  }

  @override
  Future<void> save(List<SavedPack> packs) => _file.write({
    'packs': [for (final pack in packs) pack.toJson()],
  });
}
