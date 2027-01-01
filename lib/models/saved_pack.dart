import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/json_serializable.dart';
import 'package:bttvstickers/utils/read_json_list.dart';
import 'package:uuid/uuid.dart';

/// A pack as it is saved, without the changes still being made to it.
class SavedPack implements JsonSerializable {
  const SavedPack({required this.id, required this.name, required this.emotes});

  /// The pack everyone starts with. It also holds the emotes saved up to
  /// 2.2.0, when there was only one pack.
  const SavedPack.first([this.emotes = const []])
    : id = kFirstPackId,
      name = kFirstPackName;

  factory SavedPack.create(String name) =>
      SavedPack(id: const Uuid().v4(), name: name, emotes: const []);

  factory SavedPack.fromJson(Map<String, dynamic> json) => SavedPack(
    id: json['id'] as String,
    name: json['name'] as String,
    emotes: readJsonList(json['emotes'], Emote.fromJson),
  );

  /// Stays the same when the pack is renamed or moved.
  final String id;
  final String name;
  final List<Emote> emotes;

  SavedPack withEmotes(Iterable<Emote> emotes) =>
      SavedPack(id: id, name: name, emotes: [...emotes]);

  SavedPack withName(String name) =>
      SavedPack(id: id, name: name, emotes: emotes);

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'emotes': [for (final emote in emotes) emote.toJson()],
  };
}
