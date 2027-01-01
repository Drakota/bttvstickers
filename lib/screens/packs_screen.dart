import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/saved_pack.dart';
import 'package:bttvstickers/utils/save_with_feedback.dart';
import 'package:bttvstickers/utils/sticker_count.dart';
import 'package:bttvstickers/widgets/confirm_dialog.dart';
import 'package:bttvstickers/widgets/navbar.dart';
import 'package:bttvstickers/widgets/packs/pack_name_dialog.dart';
import 'package:bttvstickers/widgets/packs/pack_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Where packs are renamed, reordered and deleted.
class PacksScreen extends StatefulWidget {
  static const routeName = "/packs";

  const PacksScreen({super.key});

  static Route<void> route() => MaterialPageRoute(
    settings: const RouteSettings(name: routeName),
    builder: (context) => const PacksScreen(),
  );

  @override
  State<PacksScreen> createState() => _PacksScreenState();
}

class _PacksScreenState extends State<PacksScreen> {
  // Shown while a move is saved, so the pack doesn't jump back until then
  List<SavedPack>? _reordered;

  Future<void> _move(List<SavedPack> packs, int from, int to) async {
    final pack = Provider.of<Pack>(context, listen: false);
    final reordered = [...packs];
    final moved = reordered.removeAt(from);
    reordered.insert(to, moved);
    setState(() => _reordered = reordered);
    await saveWithFeedback(
      context,
      save: () => pack.move(moved.id, to),
      failureMessage: "Couldn't move ${moved.name}",
    );
    // A later move may still be saving
    if (mounted && _reordered == reordered) setState(() => _reordered = null);
  }

  Future<void> _rename(SavedPack saved) async {
    final pack = Provider.of<Pack>(context, listen: false);
    final name = await askPackName(
      context,
      title: "Rename pack",
      action: "Rename",
      initialName: saved.name,
    );
    if (name == null || name == saved.name || !mounted) return;
    await saveWithFeedback(
      context,
      save: () => pack.rename(saved.id, name),
      failureMessage: "Couldn't rename ${saved.name}",
    );
  }

  Future<void> _delete(SavedPack saved) async {
    final pack = Provider.of<Pack>(context, listen: false);
    final confirmed = await confirmRemoval(
      context,
      title: "Delete ${saved.name}?",
      content:
          "This deletes the pack and its ${stickerCount(saved.emotes.length)}. "
          "It can't be undone.",
      action: "Delete",
    );
    if (!confirmed || !mounted) return;
    await saveWithFeedback(
      context,
      save: () => pack.delete(saved.id),
      failureMessage: "Couldn't delete ${saved.name}",
    );
  }

  @override
  Widget build(BuildContext context) {
    final pack = Provider.of<Pack>(context);
    final packs = _reordered ?? pack.all;

    return Scaffold(
      appBar: NavBar(
        small: true,
        centerTitle: true,
        title: Text(
          "Your packs",
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        leading: IconButton(
          tooltip: "Close",
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ReorderableListView.builder(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        buildDefaultDragHandles: false,
        itemCount: packs.length,
        onReorderItem: (from, to) => _move(packs, from, to),
        itemBuilder: (context, index) {
          final saved = packs[index];
          return PackTile(
            key: ValueKey(saved.id),
            pack: saved,
            leading: ReorderableDragStartListener(
              index: index,
              child: const Icon(Icons.drag_handle),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: "Rename",
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _rename(saved),
                ),
                IconButton(
                  tooltip: "Delete",
                  icon: const Icon(Icons.delete_outline),
                  // There's always at least one pack
                  onPressed: packs.length > 1 ? () => _delete(saved) : null,
                ),
              ],
            ),
            onTap: () {
              pack.openPack(saved.id);
              Navigator.pop(context);
            },
          );
        },
      ),
    );
  }
}
