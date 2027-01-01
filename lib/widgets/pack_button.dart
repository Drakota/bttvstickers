import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/utils/save_with_feedback.dart';
import 'package:bttvstickers/utils/sticker_count.dart';
import 'package:bttvstickers/widgets/packs/pack_chooser.dart';
import 'package:bttvstickers/widgets/packs/save_to_pack.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PackButton extends StatelessWidget {
  const PackButton({super.key});

  Future<void> _saveToAnother(BuildContext context) async {
    final target = await choosePack(context);
    if (target != null && context.mounted) await saveToPack(context, target);
  }

  @override
  Widget build(BuildContext context) {
    final pack = Provider.of<Pack>(context);
    // Tapping an emote already in the pack moves the rest back to the
    // selection, so count both
    final total = pack.added.length + pack.selected.length;
    final hasOthers = pack.all.length > 1;
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedSwitcher(
      duration: kPackButtonFadeOutTime,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0.0, 0.5),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: pack.selected.isEmpty
          ? const SizedBox.shrink()
          : Row(
              key: const ValueKey("pack-button"),
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: kPackButtonSpacing,
              children: [
                Flexible(
                  child: FilledButton.icon(
                    onPressed: () => saveWithFeedback(
                      context,
                      save: pack.seal,
                      failureMessage: "Couldn't save your pack",
                      failureMargin: kPackSaveFailureMargin,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.secondary,
                      foregroundColor: colorScheme.onSecondary,
                      elevation: kFloatingBarElevation,
                      shadowColor: Colors.black,
                      padding: kPackButtonPadding,
                      textStyle: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontSize: kPackButtonFontSize),
                    ),
                    icon: const Icon(Icons.save_outlined),
                    label: hasOthers
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  "Save to ${pack.open.name}",
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(" · $total"),
                            ],
                          )
                        : Text("Save pack · ${stickerCount(total)}"),
                  ),
                ),
                if (hasOthers && pack.picked.isNotEmpty)
                  IconButton.filled(
                    tooltip: "Save to another pack",
                    style: IconButton.styleFrom(
                      backgroundColor: colorScheme.secondary,
                      foregroundColor: colorScheme.onSecondary,
                      elevation: kFloatingBarElevation,
                      shadowColor: Colors.black,
                    ),
                    icon: const Icon(Icons.expand_more),
                    onPressed: () => _saveToAnother(context),
                  ),
              ],
            ),
    );
  }
}
