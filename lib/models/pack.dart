import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/services/pack_repository.dart';
import 'package:material_ui/material_ui.dart';

class Pack extends ChangeNotifier {
  Pack(this._repository);

  final PackRepository _repository;
  // Keyed by id for quick lookups. Maps keep insertion order, which is the
  // order the pack is shown and saved in
  Map<String, Emote> _added = {};
  final Map<String, Emote> _selected = {};
  bool _isEditing = false;
  // The saved pack keeps its emotes until the edited one is saved over it
  bool _hasSavedEmotes = false;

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

  /// Reads the saved pack, once, before the pack is shown.
  Future<void> load() async {
    final saved = await _repository.load();
    _added = {for (final emote in saved) emote.id: emote};
    _hasSavedEmotes = _added.isNotEmpty;
    notifyListeners();
  }

  /// Saves the selection after the saved pack. Done once the file is written.
  Future<void> seal() {
    _isEditing = false;
    _added.addAll(_selected);
    _selected.clear();
    _hasSavedEmotes = _added.isNotEmpty;
    notifyListeners();
    return _repository.save(_added.values.toList());
  }

  Future<void> clear() {
    _isEditing = false;
    _selected.clear();
    _added.clear();
    _hasSavedEmotes = false;
    notifyListeners();
    return _repository.save(const []);
  }

  bool isEmoteAdded(Emote emote) => _added.containsKey(emote.id);

  bool isEmoteSelected(Emote emote) => _selected.containsKey(emote.id);
}
