import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ClearPackTile extends StatelessWidget {
  const ClearPackTile({Key? key}) : super(key: key);

  Future<void> _confirmClear(BuildContext context, Pack pack) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Clear your pack?"),
        content: const Text(
          "This removes every sticker from your pack. It can't be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text("Clear"),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    pack.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Pack cleared"),
        duration: kDefaultSnackBarLifetime,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pack = Provider.of<Pack>(context);
    final error = Theme.of(context).colorScheme.error;

    return Material(
      color: error.withValues(alpha: kClearPackTileOpacity),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(
          Radius.circular(kClearPackTileBorderRadius),
        ),
        side: BorderSide(
          color: error.withValues(alpha: kClearPackTileBorderOpacity),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: pack.canClear ? () => _confirmClear(context, pack) : null,
        child: Padding(
          padding: const EdgeInsets.all(kSettingsSpacing),
          child: Row(
            children: [
              Icon(
                Icons.delete_outline,
                size: kDefaultIconSize,
                color: error,
              ),
              const SizedBox(width: kClearPackTileIconSpacing),
              Text(
                "Clear pack",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: error,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
