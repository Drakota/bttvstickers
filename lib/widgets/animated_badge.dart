import 'package:bttvstickers/constants.dart';
import 'package:material_ui/material_ui.dart';

/// Marks a paused emote as animated, since it looks like a still one.
class AnimatedBadge extends StatelessWidget {
  const AnimatedBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: kAnimatedBadgeSize,
      height: kAnimatedBadgeSize,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.play_arrow_rounded,
        size: kAnimatedBadgeIconSize,
        color: colorScheme.onSurfaceVariant,
        semanticLabel: "Animated",
      ),
    );
  }
}
