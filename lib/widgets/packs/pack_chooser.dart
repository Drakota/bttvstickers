import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/saved_pack.dart';
import 'package:bttvstickers/widgets/packs/new_pack.dart';
import 'package:bttvstickers/widgets/packs/pack_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Lets people choose a saved pack or name a new one. Returns null when it's
/// dismissed.
Future<SavedPack?> choosePack(BuildContext context) =>
    showModalBottomSheet<SavedPack>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => const _PackChooser(),
    );

class _PackChooser extends StatelessWidget {
  const _PackChooser();

  Future<void> _chooseNew(BuildContext context) async {
    final pack = await askNewPack(context);
    if (pack != null && context.mounted) Navigator.pop(context, pack);
  }

  @override
  Widget build(BuildContext context) {
    final packs = Provider.of<Pack>(context).all;

    return SafeArea(
      top: false,
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final pack in packs)
            PackTile(
              pack: pack,
              leading: const Icon(Icons.layers_outlined),
              onTap: () => Navigator.pop(context, pack),
            ),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text(kNewPackLabel),
            onTap: () => _chooseNew(context),
          ),
        ],
      ),
    );
  }
}
