import 'package:bttvstickers/models/saved_pack.dart';
import 'package:bttvstickers/widgets/packs/pack_name_dialog.dart';
import 'package:material_ui/material_ui.dart';

const kNewPackLabel = "New pack";

/// Returns null when it's cancelled. The pack still has to be saved.
Future<SavedPack?> askNewPack(BuildContext context) async {
  final name = await askPackName(
    context,
    title: kNewPackLabel,
    action: "Create",
  );
  return name == null ? null : SavedPack.create(name);
}
