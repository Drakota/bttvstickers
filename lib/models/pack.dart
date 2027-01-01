import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/extensions/first_where_or_null.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/saved_pack.dart';
import 'package:bttvstickers/models/starter_pack.dart';
import 'package:bttvstickers/services/pack_repository.dart';
import 'package:material_ui/material_ui.dart';

/// The open pack, with the changes being made to it, and the packs it's chosen
/// from.
class Pack extends ChangeNotifier {
  Pack(this._repository);

  final PackRepository _repository;
  // Always has at least one
  List<SavedPack> _packs = const [SavedPack.first()];
  String _openId = kFirstPackId;
  // Keyed for quick lookups. Maps keep insertion order, which is the
  // order the pack is shown and saved in
  Map<EmoteKey, Emote> _added = {};
  final Map<EmoteKey, Emote> _selected = {};
  bool _isEditing = false;
  // Changes made during a save wait for it, so they apply to how it ended
  Future<void> _lastSave = Future.value();
  int _pendingSaves = 0;

  List<SavedPack> get all => List.unmodifiable(_packs);
  SavedPack get open => _packs.firstWhere((pack) => pack.id == _openId);
  Iterable<Emote> get selected => _selected.values;
  Iterable<Emote> get added => _added.values;

  /// The selected emotes that the saved pack doesn't have.
  Iterable<Emote> get picked {
    final saved = _byKey(open.emotes);
    return _selected.values.where((emote) => !saved.containsKey(emote.key));
  }

  // From the first toggled emote until the pack is saved or cleared
  bool get isEditing => _isEditing;
  bool get canClear =>
      // The saved pack keeps its emotes until the edited one is saved over it
      open.emotes.isNotEmpty || _added.isNotEmpty || _selected.isNotEmpty;

  void toggleSelection(Emote emote) => _onceSaved(() => _toggle(emote));

  /// Selects the emotes that the pack doesn't have yet.
  void selectAll(Iterable<Emote> emotes) => _onceSaved(() {
    final missing = _byKey(emotes.where((emote) => !isEmoteAdded(emote)));
    if (missing.isEmpty) return;
    _isEditing = true;
    _selected.addAll(missing);
    notifyListeners();
  });

  /// Opens another pack. Emotes picked but not saved yet come along, so they
  /// can go in any pack. Ones removed but not saved are back.
  void openPack(String id) => _onceSaved(() {
    if (id == _openId) return;
    _open(id, picked.toList());
    notifyListeners();
  });

  void _onceSaved(VoidCallback change) {
    if (_pendingSaves > 0) {
      _lastSave.then((_) => change());
    } else {
      change();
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
    _open(_packs.first.id, const []);
    notifyListeners();
    // The keyboard only shows what is saved
    if (saved == null) await _repository.save(_packs);
  }

  void _open(String id, Iterable<Emote> picked) {
    _openId = id;
    _added = _byKey(open.emotes);
    final selected = _byKey(picked.where((emote) => !isEmoteAdded(emote)));
    _selected
      ..clear()
      ..addAll(selected);
    _isEditing = _selected.isNotEmpty;
  }

  Map<EmoteKey, Emote> _byKey(Iterable<Emote> emotes) => {
    for (final emote in emotes) emote.key: emote,
  };

  Future<void> seal() => _afterLastSave(() async {
    final emotes = {..._added, ..._selected};
    // Everything was unselected before retrying. Only clear empties the pack
    if (emotes.isEmpty) return;
    await _saveEmotes(open, emotes.values);
  });

  Future<void> clear() => _afterLastSave(() => _saveEmotes(open, const []));

  /// Saves the picked emotes to [target], which is added when it's new, and
  /// opens it.
  Future<void> saveTo(SavedPack target) => _afterLastSave(() {
    final saved = _packs.firstWhereOrNull((pack) => pack.id == target.id);
    final emotes = _byKey([...?saved?.emotes, ...picked]);
    return _saveEmotes(saved ?? target, emotes.values);
  });

  Future<void> rename(String id, String name) => _afterLastSave(
    () => _savePacks([
      for (final pack in _packs) pack.id == id ? pack.withName(name) : pack,
    ]),
  );

  /// Moves a pack to [index] in the list.
  Future<void> move(String id, int index) => _afterLastSave(() {
    final packs = [..._packs];
    final from = packs.indexWhere((pack) => pack.id == id);
    return _savePacks(packs..insert(index, packs.removeAt(from)));
  });

  /// Deletes a pack, unless it's the only one.
  Future<void> delete(String id) => _afterLastSave(() async {
    final others = _packs.where((pack) => pack.id != id).toList();
    if (others.isEmpty) return;
    final picked = this.picked.toList();
    await _savePacks(others);
    if (id == _openId) _open(others.first.id, picked);
  });

  Future<void> _afterLastSave(Future<void> Function() save) {
    _pendingSaves++;
    final result = _lastSave
        .then((_) => save())
        .then((_) => notifyListeners())
        .whenComplete(() {
          _pendingSaves--;
        });
    _lastSave = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<void> _saveEmotes(SavedPack pack, Iterable<Emote> emotes) async {
    final changed = pack.withEmotes(emotes);
    final isNew = _packs.every((saved) => saved.id != pack.id);
    await _savePacks([
      for (final saved in _packs) saved.id == pack.id ? changed : saved,
      if (isNew) changed,
    ]);
    _open(pack.id, const []);
  }

  Future<void> _savePacks(List<SavedPack> packs) async {
    await _repository.save(packs);
    _packs = packs;
  }

  bool isEmoteAdded(Emote emote) => _added.containsKey(emote.key);

  bool isEmoteSelected(Emote emote) => _selected.containsKey(emote.key);
}
