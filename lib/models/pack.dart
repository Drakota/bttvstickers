import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/json_serializable.dart';
import 'package:bttvstickers/utils/file_helpers.dart';
import 'package:material_ui/material_ui.dart';

class Pack extends ChangeNotifier implements JsonSerializable {
  // Keyed by id for quick lookups. Maps keep insertion order, which is the
  // order the pack is shown and saved in
  Map<String, Emote> _added = {};
  final Map<String, Emote> _selected = {};
  bool _isEditing = false;
  // The saved pack keeps its emotes until the edited one is saved over it
  bool _hasSavedEmotes = false;
  final String _fileName = kPackFileName;

  Pack() {
    fromJson(getJsonFromFile(_fileName));
  }

  Iterable<Emote> get selected => _selected.values;
  Iterable<Emote> get added => _added.values;
  // From the first toggled emote until the pack is saved or cleared
  bool get isEditing => _isEditing;
  bool get canClear =>
      _hasSavedEmotes || _added.isNotEmpty || _selected.isNotEmpty;

  void toggleSelection(Emote emote) {
    _isEditing = true;
    if (isEmoteAdded(emote)) {
      _added.remove(emote.id);
      _selected.addAll(_added);
      _added.clear();
    } else if (!isEmoteSelected(emote)) {
      _selected[emote.id] = emote;
    } else {
      _selected.remove(emote.id);
    }
    notifyListeners();
  }

  void seal() {
    _isEditing = false;
    _added.addAll(_selected);
    _selected.clear();
    _hasSavedEmotes = _added.isNotEmpty;
    saveModelToJsonFile(this, _fileName);
    notifyListeners();
  }

  void clear() {
    _isEditing = false;
    _selected.clear();
    _added.clear();
    _hasSavedEmotes = false;
    saveModelToJsonFile(this, _fileName);
    notifyListeners();
  }

  bool isEmoteAdded(Emote emote) => _added.containsKey(emote.id);

  bool isEmoteSelected(Emote emote) => _selected.containsKey(emote.id);

  Future<void> fromJson(Future<Map<String, dynamic>> futureJson) async {
    var json = await futureJson;
    final emotes = json['emotes'] as List<dynamic>?;
    if (emotes != null) {
      final saved = emotes.cast<Map<String, dynamic>>().map(Emote.fromJson);
      _added = {for (final emote in saved) emote.id: emote};
      _hasSavedEmotes = _added.isNotEmpty;
    }
    notifyListeners();
  }

  @override
  Map<String, dynamic> toJson() {
    return {'emotes': _added.values.map((e) => e.toJson()).toList()};
  }
}
