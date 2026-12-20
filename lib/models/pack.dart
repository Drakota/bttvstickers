import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/extensions/first_where_or_null.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/json_serializable.dart';
import 'package:bttvstickers/utils/file_helpers.dart';
import 'package:material_ui/material_ui.dart';

class Pack extends ChangeNotifier implements JsonSerializable {
  List<Emote> _added = [];
  List<Emote> _selected = [];
  bool _isEditing = false;
  final String _fileName = kPackFileName;

  Pack() {
    fromJson(getJsonFromFile(_fileName));
  }

  List<Emote> get selected => _selected;
  List<Emote> get added => _added;
  // From the first toggled emote until the pack is saved or cleared
  bool get isEditing => _isEditing;

  toggleSelection(Emote emote) {
    _isEditing = true;
    if (isEmoteAdded(emote)) {
      _added.removeWhere((e) => e.id == emote.id);
      _selected += _added;
      _added.clear();
    } else if (!isEmoteSelected(emote)) {
      _selected.add(emote);
    } else {
      _selected.removeWhere((e) => e.id == emote.id);
    }
    notifyListeners();
  }

  seal() {
    _isEditing = false;
    _added += _selected;
    _selected.clear();
    saveModelToJsonFile(this, _fileName);
    notifyListeners();
  }

  clear() {
    _isEditing = false;
    _selected.clear();
    _added.clear();
    saveModelToJsonFile(this, _fileName);
    notifyListeners();
  }

  isEmoteAdded(Emote emote) {
    return _added.firstWhereOrNull((e) => e.id == emote.id) != null;
  }

  isEmoteSelected(Emote emote) {
    return _selected.firstWhereOrNull((e) => e.id == emote.id) != null;
  }

  fromJson(Future<Map<String, dynamic>> futureJson) async {
    var json = await futureJson;
    List<dynamic>? emotes = json['emotes'];
    if (emotes != null) {
      _added = emotes.map((item) => Emote.fromJson(item)).toList();
    }
    notifyListeners();
  }

  @override
  toJson() {
    return {
      'emotes': _added.map((e) => e.toJson()).toList(),
    };
  }
}
