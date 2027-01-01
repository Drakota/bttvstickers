import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/utils/save_with_feedback.dart';
import 'package:bttvstickers/widgets/confirm_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ClearPackTile extends StatelessWidget {
  const ClearPackTile({super.key});

  // The name only helps to tell packs apart
  String _nameOf(Pack pack) =>
      pack.all.length > 1 ? pack.open.name : "your pack";

  Future<void> _confirmClear(BuildContext context, Pack pack) async {
    final name = _nameOf(pack);
    final confirmed = await confirmRemoval(
      context,
      title: "Clear $name?",
      content: "This removes every sticker from $name. It can't be undone.",
      action: "Clear",
    );
    if (!confirmed || !context.mounted) return;
    await saveWithFeedback(
      context,
      save: pack.clear,
      successMessage: "Pack cleared",
      failureMessage: "Couldn't clear $name",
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
              Icon(Icons.delete_outline, size: kDefaultIconSize, color: error),
              const SizedBox(width: kClearPackTileIconSpacing),
              Expanded(
                child: Text(
                  pack.all.length > 1
                      ? "Clear ${pack.open.name}"
                      : "Clear pack",
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(color: error),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
