import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/saved_pack.dart';
import 'package:bttvstickers/models/starter_pack.dart';
import 'package:bttvstickers/services/pack_repository.dart';
import 'package:material_ui/material_ui.dart';

class Pack extends ChangeNotifier {
  Pack(this._repository);

  final PackRepository _repository;
  // Always has at least one, and the first is the one being edited
  List<SavedPack> _packs = const [SavedPack.first()];
  // Keyed for quick lookups. Maps keep insertion order, which is the
  // order the pack is shown and saved in
  Map<EmoteKey, Emote> _added = {};
  final Map<EmoteKey, Emote> _selected = {};
  bool _isEditing = false;
  // Changes made during a save wait for it, so they apply to how it ended
  Future<void> _lastSave = Future.value();
  int _pendingSaves = 0;

  Iterable<Emote> get selected => _selected.values;
  Iterable<Emote> get added => _added.values;
  // From the first toggled emote until the pack is saved or cleared
  bool get isEditing => _isEditing;
  bool get canClear =>
      // The saved pack keeps its emotes until the edited one is saved over it
      _packs.first.emotes.isNotEmpty ||
      _added.isNotEmpty ||
      _selected.isNotEmpty;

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
      _added.remove(emote.key);
      _selected.addAll(_added);
      _added.clear();
    } else if (!isEmoteSelected(emote)) {
      _selected[emote.key] = emote;
    } else {
      _selected.remove(emote.key);
    }
    notifyListeners();
  }

  /// Reads the saved packs, once, before the pack is shown.
  Future<void> load() async {
    final saved = await _repository.load();
    _packs = saved ?? [starterPack()];
    _added = {for (final emote in _packs.first.emotes) emote.key: emote};
    notifyListeners();
    // The keyboard only shows what is saved
    if (saved == null) await _repository.save(_packs);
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

  Future<void> _save(Map<EmoteKey, Emote> emotes) async {
    final packs = [_packs.first.withEmotes(emotes.values), ..._packs.skip(1)];
    await _repository.save(packs);
    _packs = packs;
    _added = emotes;
    _selected.clear();
    _isEditing = false;
    notifyListeners();
  }

  bool isEmoteAdded(Emote emote) => _added.containsKey(emote.key);

  bool isEmoteSelected(Emote emote) => _selected.containsKey(emote.key);
}
