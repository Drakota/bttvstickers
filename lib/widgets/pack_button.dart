import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/utils/save_with_feedback.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PackButton extends StatelessWidget {
  const PackButton({super.key});

  @override
  Widget build(BuildContext context) {
    final pack = Provider.of<Pack>(context);
    // Tapping an emote already in the pack moves the rest back to the
    // selection, so count both
    final total = pack.added.length + pack.selected.length;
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
          : FilledButton.icon(
              key: const ValueKey("pack-button"),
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
                textStyle: const TextStyle(
                  fontSize: kPackButtonFontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
              icon: const Icon(Icons.save_outlined),
              label: Text("Save pack · $total sticker${total > 1 ? "s" : ""}"),
            ),
    );
  }
}
