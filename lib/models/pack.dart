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
  // Changes made during a save wait for it, so they apply to how it ended
  Future<void> _lastSave = Future.value();
  int _pendingSaves = 0;

  Iterable<Emote> get selected => _selected.values;
  Iterable<Emote> get added => _added.values;
  // From the first toggled emote until the pack is saved or cleared
  bool get isEditing => _isEditing;
  bool get canClear =>
      _hasSavedEmotes || _added.isNotEmpty || _selected.isNotEmpty;

  void toggleSelection(Emote emote) {
    if (_pendingSaves > 0) {
      _lastSave.then((_) => _toggle(emote));
    } else {
      _toggle(emote);
    }
  }

  void _toggle(Emote emote) {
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

  Future<void> seal() => _afterLastSave(() async {
    final emotes = {..._added, ..._selected};
    // Everything was unselected before retrying. Only clear empties the pack
    if (emotes.isEmpty) return;
    await _save(emotes);
  });

  Future<void> clear() => _afterLastSave(() => _save({}));

  Future<void> _afterLastSave(Future<void> Function() save) {
    _pendingSaves++;
    final result = _lastSave.then((_) => save()).whenComplete(() {
      _pendingSaves--;
    });
    _lastSave = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<void> _save(Map<String, Emote> emotes) async {
    await _repository.save(emotes.values);
    _added = emotes;
    _selected.clear();
    _isEditing = false;
    _hasSavedEmotes = emotes.isNotEmpty;
    notifyListeners();
  }

  bool isEmoteAdded(Emote emote) => _added.containsKey(emote.id);

  bool isEmoteSelected(Emote emote) => _selected.containsKey(emote.id);
}
