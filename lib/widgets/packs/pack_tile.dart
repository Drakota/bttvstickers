import 'package:bttvstickers/models/saved_pack.dart';
import 'package:bttvstickers/utils/sticker_count.dart';
import 'package:material_ui/material_ui.dart';

class PackTile extends StatelessWidget {
  final SavedPack pack;
  final Widget leading;
  final Widget? trailing;
  final void Function() onTap;

  const PackTile({
    super.key,
    required this.pack,
    required this.leading,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: leading,
      title: Text(pack.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(stickerCount(pack.emotes.length)),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
